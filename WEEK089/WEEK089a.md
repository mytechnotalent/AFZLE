# Week 89a: Every Line and Every Step in GDB

This is the second notebook of [Week 89](WEEK089.md), *Doors and Lifts: The Hand and Things That Move*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 88a](../WEEK088/WEEK088a.md) has stopped. There you also find the source code of `doors`, and the way into `gdb`.

#### Step 37 of 75, line 119: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562c90 <main.main_Doors+5>:    call   0x555555564dff <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c95     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562c90` and is now `0x555555562c95`. The instruction is 5 bytes long (`e8 6a 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 75, line 120: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562c95 <main.main_Doors+10>:    call   0x555555565ffe <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c9a     <main.main_Doors+15>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_double = {0xfffffbff000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0xff, 0xfb, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_int64 = {0xfffffbff000c6908, 0x0}, uint128 = 0xfffffbff000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_double = {0x3f80003c, 0xc2d8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xd8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_int64 = {0x3f80003c, 0xc2d8ab0900000000}, uint128 = 0xc2d8ab0900000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_double = {0x3f80003c, 0xc2c8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xc8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_int64 = {0x3f80003c, 0xc2c8ab0900000000}, uint128 = 0xc2c8ab0900000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_double = {0x3f80003c, 0xc2d8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xd8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_int64 = {0x3f80003c, 0xc2d8ab0900000000}, uint128 = 0xc2d8ab0900000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc08888a9}, v2_double = {0x8000000080000000, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x8000000080000000, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v8_half = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v4_float = {0x0, 0xbf80001e, 0x0, 0x4340002d}, v2_double = {0xbf80001e00000000, 0x4340002d00000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1e, 0x0, 0x80, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x2d, 0x0, 0x40, 0x43}, v8_int16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v4_int32 = {0x0, 0xbf80001e, 0x0, 0x4340002d}, v2_int64 = {0xbf80001e00000000, 0x4340002d00000000}, uint128 = 0x4340002d00000000bf80001e00000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43000000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x45` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x5555579562a0`. `rip` was `0x555555562c95` and is now `0x555555562c9a`. The instruction is 5 bytes long (`e8 64 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 75, line 121: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562c9a <main.main_Doors+15>:    call   0x55555556440b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
* rcx 0x7                7                      r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555afddf0     93824998170096         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c9f     <main.main_Doors+20>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_double = {0x3f80003c, 0xc2c8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xc8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_int64 = {0x3f80003c, 0xc2c8ab0900000000}, uint128 = 0xc2c8ab0900000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_double = {0x0, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x0, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_double = {0x3f80003c, 0xc2d8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xd8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_int64 = {0x3f80003c, 0xc2d8ab0900000000}, uint128 = 0xc2d8ab0900000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555afddf0`. `rsi` was `0xb44` and is now `0x555558042790`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562c9a` and is now `0x555555562c9f`. The instruction is 5 bytes long (`e8 6c 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 75, line 122: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562c9f <main.main_Doors+20>:    call   0x55555556668f <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562ca4     <main.main_Doors+25>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555afddf0` and is now `0x555555905ea8`. `rsi` was `0x555558042790` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043450`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4d10`. `r10` was `0x5555556e2094` and is now `0x5555558fd368`. `rip` was `0x555555562c9f` and is now `0x555555562ca4`. The instruction is 5 bytes long (`e8 eb 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 75, line 123: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562ca4 <main.main_Doors+25>:    call   0x555555563d6c <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562ca9     <main.main_Doors+30>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rsi` was `0x0` and is now `0x555558043450`. `r11` was `0x5555579562a0` and is now `0x5555558fd3b8`. `rip` was `0x555555562ca4` and is now `0x555555562ca9`. The instruction is 5 bytes long (`e8 c3 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 75, line 124: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562ca9 <main.main_Doors+30>:    call   0x555555564427 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cae     <main.main_Doors+35>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5900, 0xffe1, 0xac00, 0xffb6, 0xa700, 0x1e, 0x9e00, 0x39}, v8_half = {0x5900, 0xffe1, 0xac00, 0xffb6, 0xa700, 0x1e, 0x9e00, 0x39}, v4_float = {0xffe15900, 0xffb6ac00, 0x1ea700, 0x399e00}, v2_double = {0xffb6ac00ffe15900, 0x399e00001ea700}, v16_int8 = {0x0, 0x59, 0xe1, 0xff, 0x0, 0xac, 0xb6, 0xff, 0x0, 0xa7, 0x1e, 0x0, 0x0, 0x9e, 0x39, 0x0}, v8_int16 = {0x5900, 0xffe1, 0xac00, 0xffb6, 0xa700, 0x1e, 0x9e00, 0x39}, v4_int32 = {0xffe15900, 0xffb6ac00, 0x1ea700, 0x399e00}, v2_int64 = {0xffb6ac00ffe15900, 0x399e00001ea700}, uint128 = 0x399e00001ea700ffb6ac00ffe15900}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x306a, 0xfa6d, 0xffff, 0xffff, 0x0, 0x0, 0xb600, 0xf}, v8_half = {0x306a, 0xfa6d, 0xffff, 0xffff, 0x0, 0x0, 0xb600, 0xf}, v4_float = {0xfa6d306a, 0xffffffff, 0x0, 0xfb600}, v2_double = {0xfffffffffa6d306a, 0xfb60000000000}, v16_int8 = {0x6a, 0x30, 0x6d, 0xfa, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb6, 0xf, 0x0}, v8_int16 = {0x306a, 0xfa6d, 0xffff, 0xffff, 0x0, 0x0, 0xb600, 0xf}, v4_int32 = {0xfa6d306a, 0xffffffff, 0x0, 0xfb600}, v2_int64 = {0xfffffffffa6d306a, 0xfb60000000000}, uint128 = 0xfb60000000000fffffffffa6d306a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x2120, 0xe19, 0x0, 0x0, 0x5900, 0xffe1, 0xac00, 0xffb6}, v8_half = {0x2120, 0xe19, 0x0, 0x0, 0x5900, 0xffe1, 0xac00, 0xffb6}, v4_float = {0xe192120, 0x0, 0xffe15900, 0xffb6ac00}, v2_double = {0xe192120, 0xffb6ac00ffe15900}, v16_int8 = {0x20, 0x21, 0x19, 0xe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x59, 0xe1, 0xff, 0x0, 0xac, 0xb6, 0xff}, v8_int16 = {0x2120, 0xe19, 0x0, 0x0, 0x5900, 0xffe1, 0xac00, 0xffb6}, v4_int32 = {0xe192120, 0x0, 0xffe15900, 0xffb6ac00}, v2_int64 = {0xe192120, 0xffb6ac00ffe15900}, uint128 = 0xffb6ac00ffe15900000000000e192120}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_double = {0x3f80003c, 0xc2c8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xc8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_int64 = {0x3f80003c, 0xc2c8ab0900000000}, uint128 = 0xc2c8ab0900000000000000003f80003c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xb010, 0x1b56, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb010, 0x1b56, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1b56b010, 0x0, 0x0, 0x0}, v2_double = {0x1b56b010, 0x0}, v16_int8 = {0x10, 0xb0, 0x56, 0x1b, 0x0 <repeats 12 times>}, v8_int16 = {0xb010, 0x1b56, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1b56b010, 0x0, 0x0, 0x0}, v2_int64 = {0x1b56b010, 0x0}, uint128 = 0x1b56b010}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xbb8b, 0xf415, 0x6382, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbb8b, 0xf415, 0x6382, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf415bb8b, 0x6382, 0x0, 0x0}, v2_double = {0x6382f415bb8b, 0x0}, v16_int8 = {0x8b, 0xbb, 0x15, 0xf4, 0x82, 0x63, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xbb8b, 0xf415, 0x6382, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf415bb8b, 0x6382, 0x0, 0x0}, v2_int64 = {0x6382f415bb8b, 0x0}, uint128 = 0x6382f415bb8b}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x5900, 0xffe1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5900, 0xffe1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffe15900, 0x0, 0x0, 0x0}, v2_double = {0xffe15900, 0x0}, v16_int8 = {0x0, 0x59, 0xe1, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x5900, 0xffe1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffe15900, 0x0, 0x0, 0x0}, v2_int64 = {0xffe15900, 0x0}, uint128 = 0xffe15900}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xb010, 0x1b56, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb010, 0x1b56, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1b56b010, 0x0, 0x0, 0x0}, v2_double = {0x1b56b010, 0x0}, v16_int8 = {0x10, 0xb0, 0x56, 0x1b, 0x0 <repeats 12 times>}, v8_int16 = {0xb010, 0x1b56, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1b56b010, 0x0, 0x0, 0x0}, v2_int64 = {0x1b56b010, 0x0}, uint128 = 0x1b56b010}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0xf241, 0x14b1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf241, 0x14b1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x14b1f241, 0x0, 0x0, 0x0}, v2_double = {0x14b1f241, 0x0}, v16_int8 = {0x41, 0xf2, 0xb1, 0x14, 0x0 <repeats 12 times>}, v8_int16 = {0xf241, 0x14b1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x14b1f241, 0x0, 0x0, 0x0}, v2_int64 = {0x14b1f241, 0x0}, uint128 = 0x14b1f241}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x6383, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x6383, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x6383, 0x0, 0x0}, v2_double = {0x638300000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x83, 0x63, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x6383, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x6383, 0x0, 0x0}, v2_int64 = {0x638300000000, 0x0}, uint128 = 0x638300000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x443c, 0x0, 0x447c, 0x0, 0x4420, 0x0, 0x4420}, v8_half = {0x0, 0x443c, 0x0, 0x447c, 0x0, 0x4420, 0x0, 0x4420}, v4_float = {0x443c0000, 0x447c0000, 0x44200000, 0x44200000}, v2_double = {0x447c0000443c0000, 0x4420000044200000}, v16_int8 = {0x0, 0x0, 0x3c, 0x44, 0x0, 0x0, 0x7c, 0x44, 0x0, 0x0, 0x20, 0x44, 0x0, 0x0, 0x20, 0x44}, v8_int16 = {0x0, 0x443c, 0x0, 0x447c, 0x0, 0x4420, 0x0, 0x4420}, v4_int32 = {0x443c0000, 0x447c0000, 0x44200000, 0x44200000}, v2_int64 = {0x447c0000443c0000, 0x4420000044200000}, uint128 = 0x4420000044200000447c0000443c0000}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x413c, 0x0, 0xc120, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x413c, 0x0, 0xc120, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x413c0000, 0xc1200000, 0x0, 0x0}, v2_double = {0xc1200000413c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x3c, 0x41, 0x0, 0x0, 0x20, 0xc1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x413c, 0x0, 0xc120, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x413c0000, 0xc1200000, 0x0, 0x0}, v2_int64 = {0xc1200000413c0000, 0x0}, uint128 = 0xc1200000413c0000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043450` and is now `0x555558042790`. `rdi` was `0x555558043450` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d10` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x5555558fd3b8` and is now `0x7c7f`. `rip` was `0x555555562ca9` and is now `0x555555562cae`. The instruction is 5 bytes long (`e8 79 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 75, line 125: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cae <main.main_Doors+35>:    call   0x55555556604a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb3     <main.main_Doors+40>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x555558042790` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x5555579562a0`. `rip` was `0x555555562cae` and is now `0x555555562cb3`. The instruction is 5 bytes long (`e8 97 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 75, line 126: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562cb3 <main.main_Doors+40>:    call   0x555555564f14 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1967b            104059               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb8     <main.main_Doors+45>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2c04, 0xa4f7, 0x6141, 0x3fef, 0xb974, 0xfb4f, 0x69e, 0x4001}, v8_half = {0x2c04, 0xa4f7, 0x6141, 0x3fef, 0xb974, 0xfb4f, 0x69e, 0x4001}, v4_float = {0xa4f72c04, 0x3fef6141, 0xfb4fb974, 0x4001069e}, v2_double = {0x3fef6141a4f72c04, 0x4001069efb4fb974}, v16_int8 = {0x4, 0x2c, 0xf7, 0xa4, 0x41, 0x61, 0xef, 0x3f, 0x74, 0xb9, 0x4f, 0xfb, 0x9e, 0x6, 0x1, 0x40}, v8_int16 = {0x2c04, 0xa4f7, 0x6141, 0x3fef, 0xb974, 0xfb4f, 0x69e, 0x4001}, v4_int32 = {0xa4f72c04, 0x3fef6141, 0xfb4fb974, 0x4001069e}, v2_int64 = {0x3fef6141a4f72c04, 0x4001069efb4fb974}, uint128 = 0x4001069efb4fb9743fef6141a4f72c04}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb974, 0xfb4f, 0x69e, 0x4001, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb974, 0xfb4f, 0x69e, 0x4001, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb4fb974, 0x4001069e, 0x0, 0x0}, v2_double = {0x4001069efb4fb974, 0x0}, v16_int8 = {0x74, 0xb9, 0x4f, 0xfb, 0x9e, 0x6, 0x1, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb974, 0xfb4f, 0x69e, 0x4001, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb4fb974, 0x4001069e, 0x0, 0x0}, v2_int64 = {0x4001069efb4fb974, 0x0}, uint128 = 0x4001069efb4fb974}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x1967b`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562cb3` and is now `0x555555562cb8`. The instruction is 5 bytes long (`e8 5c 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 75, line 127: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Doors+45>:    jmp    0x555555562c3d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1967b            104059                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562cb8` and is now `0x555555562c3d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 75, line 101: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Next>:    call   0x555555564ed5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c42     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe650, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe650, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe650, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe650, 0x7ffff4dbeb48}, v16_int8 = {0x50, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe650, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe650, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe650, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe650}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1967b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5f0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`e8 93 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 75, line 102: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c44     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c42` and is now `0x555555562c44`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 75, line 103: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Next+7>:    je     0x555555562cba <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c46     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c44` and is now `0x555555562c46`. The instruction is 2 bytes long (`74 74`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 75, line 104: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c46 <main.main_Next+9>:    call   0x555555564c3b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                    * r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4b     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe5f0` and is now `0x5555556e2094`. `r11` was `0x1` and is now `0x2`. `rip` was `0x555555562c46` and is now `0x555555562c4b`. The instruction is 5 bytes long (`e8 f0 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 75, line 105: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Next+14>:    call   0x555555564d05 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c50     <main.main_Next+19>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_double = {0x408aaa8b, 0x0}, v16_int8 = {0x8b, 0xaa, 0x8a, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_int64 = {0x408aaa8b, 0x0}, uint128 = 0x408aaa8b}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c4b` and is now `0x555555562c50`. The instruction is 5 bytes long (`e8 b5 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 75, line 106: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Next+19>:    lea    rdi,[rip+0x18275d]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c57     <main.main_Next+26>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53b4`. `rip` was `0x555555562c50` and is now `0x555555562c57`. The instruction is 7 bytes long (`48 8d 3d 5d 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 75, line 107: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Next+26>:    movss  xmm0,DWORD PTR [rip+0x32d355]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0xab    0xaa    0x8a    0x40
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5f     <main.main_Next+34>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0xab    0xaa    0x8a    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x408aaaab, 0x0, 0x0, 0x0}, v2_double = {0x408aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x8a, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x408aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x408aaaab, 0x0}, uint128 = 0x408aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 4.333333. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c5f`. The instruction is 8 bytes long (`f3 0f 10 05 55 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `ab aa 8a 40`. The lowest byte stands first. Reading does not change them. As a float that is 4.333333.

#### Step 53 of 75, line 108: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Next+34>:    movss  xmm1,DWORD PTR [rip+0x32d351]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c67     <main.main_Next+42>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c5f` and is now `0x555555562c67`. The instruction is 8 bytes long (`f3 0f 10 0d 51 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 54 of 75, line 109: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Next+42>:    call   0x5555555651da <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978740     93825030129472         ss     0x2b               43
* rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6c     <main.main_Next+47>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43000000`. `r10` was `0x5555556e2094` and is now `0x555557978740`. `rip` was `0x555555562c67` and is now `0x555555562c6c`. The instruction is 5 bytes long (`e8 6e 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 75, line 110: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c6c <main.main_Next+47>:    lea    rdi,[rip+0x182741]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c73     <main.main_Next+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c6c` and is now `0x555555562c73`. The instruction is 7 bytes long (`48 8d 3d 41 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 75, line 111: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+54>:    call   0x555555565247 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c78     <main.main_Next+59>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c73` and is now `0x555555562c78`. The instruction is 5 bytes long (`e8 cf 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 75, line 112: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c78 <main.main_Next+59>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c7d     <main.main_Next+64>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53b4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53b4` and is now `0x45`. `rip` was `0x555555562c78` and is now `0x555555562c7d`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 75, line 113: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+64>:    call   0x555555562db6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c82     <main.main_Next+69>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x555557978740` and is now `0x5555556e2094`. `rip` was `0x555555562c7d` and is now `0x555555562c82`. The instruction is 5 bytes long (`e8 34 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 75, line 114: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+69>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c84     <main.main_Next+71>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c84`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 75, line 115: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Next+71>:    je     0x555555562c8b <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c8b     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c84` and is now `0x555555562c8b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 75, line 118: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562c8b <main.main_Doors>:    call   0x555555563357 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c90     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c8b` and is now `0x555555562c90`. The instruction is 5 bytes long (`e8 c7 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 75, line 119: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562c90 <main.main_Doors+5>:    call   0x555555564dff <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c95     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562c90` and is now `0x555555562c95`. The instruction is 5 bytes long (`e8 6a 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 75, line 120: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562c95 <main.main_Doors+10>:    call   0x555555565ffe <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c9a     <main.main_Doors+15>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_double = {0x3f80003c, 0xc2e155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xe1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_int64 = {0x3f80003c, 0xc2e155b800000000}, uint128 = 0xc2e155b800000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_double = {0x3f80003c, 0xc2d155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xd1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_int64 = {0x3f80003c, 0xc2d155b800000000}, uint128 = 0xc2d155b800000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_double = {0x3f80003c, 0xc2e155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xe1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_int64 = {0x3f80003c, 0xc2e155b800000000}, uint128 = 0xc2e155b800000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc10888a9}, v2_double = {0x8000000080000000, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x8000000080000000, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v8_half = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v4_float = {0x0, 0xbf80001e, 0x0, 0x4340002d}, v2_double = {0xbf80001e00000000, 0x4340002d00000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1e, 0x0, 0x80, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x2d, 0x0, 0x40, 0x43}, v8_int16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v4_int32 = {0x0, 0xbf80001e, 0x0, 0x4340002d}, v2_int64 = {0xbf80001e00000000, 0x4340002d00000000}, uint128 = 0x4340002d00000000bf80001e00000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43000000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x45` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x2` and is now `0x5555579562a0`. `rip` was `0x555555562c95` and is now `0x555555562c9a`. The instruction is 5 bytes long (`e8 64 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 75, line 121: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562c9a <main.main_Doors+15>:    call   0x55555556440b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
* rcx 0x7                7                      r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555afddf0     93824998170096         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c9f     <main.main_Doors+20>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_double = {0x3f80003c, 0xc2d155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xd1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_int64 = {0x3f80003c, 0xc2d155b800000000}, uint128 = 0xc2d155b800000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_double = {0x3f80003c, 0xc2e155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xe1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_int64 = {0x3f80003c, 0xc2e155b800000000}, uint128 = 0xc2e155b800000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555afddf0`. `rsi` was `0xb44` and is now `0x555558042790`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562c9a` and is now `0x555555562c9f`. The instruction is 5 bytes long (`e8 6c 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 75, line 122: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562c9f <main.main_Doors+20>:    call   0x55555556668f <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562ca4     <main.main_Doors+25>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555afddf0` and is now `0x555555905ea8`. `rsi` was `0x555558042790` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043450`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4d10`. `r10` was `0x5555556e2094` and is now `0x5555558fd368`. `rip` was `0x555555562c9f` and is now `0x555555562ca4`. The instruction is 5 bytes long (`e8 eb 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 75, line 123: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562ca4 <main.main_Doors+25>:    call   0x555555563d6c <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562ca9     <main.main_Doors+30>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rsi` was `0x0` and is now `0x555558043450`. `r11` was `0x5555579562a0` and is now `0x5555558fd3b8`. `rip` was `0x555555562ca4` and is now `0x555555562ca9`. The instruction is 5 bytes long (`e8 c3 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 75, line 124: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562ca9 <main.main_Doors+30>:    call   0x555555564427 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cae     <main.main_Doors+35>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e00, 0xffe1, 0xe700, 0xffb5, 0xa200, 0x1e, 0x4800, 0x3a}, v8_half = {0x5e00, 0xffe1, 0xe700, 0xffb5, 0xa200, 0x1e, 0x4800, 0x3a}, v4_float = {0xffe15e00, 0xffb5e700, 0x1ea200, 0x3a4800}, v2_double = {0xffb5e700ffe15e00, 0x3a4800001ea200}, v16_int8 = {0x0, 0x5e, 0xe1, 0xff, 0x0, 0xe7, 0xb5, 0xff, 0x0, 0xa2, 0x1e, 0x0, 0x0, 0x48, 0x3a, 0x0}, v8_int16 = {0x5e00, 0xffe1, 0xe700, 0xffb5, 0xa200, 0x1e, 0x4800, 0x3a}, v4_int32 = {0xffe15e00, 0xffb5e700, 0x1ea200, 0x3a4800}, v2_int64 = {0xffb5e700ffe15e00, 0x3a4800001ea200}, uint128 = 0x3a4800001ea200ffb5e700ffe15e00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x4818, 0xfa5a, 0xffff, 0xffff, 0x0, 0x0, 0xd100, 0xf}, v8_half = {0x4818, 0xfa5a, 0xffff, 0xffff, 0x0, 0x0, 0xd100, 0xf}, v4_float = {0xfa5a4818, 0xffffffff, 0x0, 0xfd100}, v2_double = {0xfffffffffa5a4818, 0xfd10000000000}, v16_int8 = {0x18, 0x48, 0x5a, 0xfa, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd1, 0xf, 0x0}, v8_int16 = {0x4818, 0xfa5a, 0xffff, 0xffff, 0x0, 0x0, 0xd100, 0xf}, v4_int32 = {0xfa5a4818, 0xffffffff, 0x0, 0xfd100}, v2_int64 = {0xfffffffffa5a4818, 0xfd10000000000}, uint128 = 0xfd10000000000fffffffffa5a4818}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xc6d5, 0xeb9, 0x0, 0x0, 0x5e00, 0xffe1, 0xe700, 0xffb5}, v8_half = {0xc6d5, 0xeb9, 0x0, 0x0, 0x5e00, 0xffe1, 0xe700, 0xffb5}, v4_float = {0xeb9c6d5, 0x0, 0xffe15e00, 0xffb5e700}, v2_double = {0xeb9c6d5, 0xffb5e700ffe15e00}, v16_int8 = {0xd5, 0xc6, 0xb9, 0xe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5e, 0xe1, 0xff, 0x0, 0xe7, 0xb5, 0xff}, v8_int16 = {0xc6d5, 0xeb9, 0x0, 0x0, 0x5e00, 0xffe1, 0xe700, 0xffb5}, v4_int32 = {0xeb9c6d5, 0x0, 0xffe15e00, 0xffb5e700}, v2_int64 = {0xeb9c6d5, 0xffb5e700ffe15e00}, uint128 = 0xffb5e700ffe15e00000000000eb9c6d5}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_double = {0x3f80003c, 0xc2d155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xd1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_int64 = {0x3f80003c, 0xc2d155b800000000}, uint128 = 0xc2d155b800000000000000003f80003c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x96d0, 0x1bc8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x96d0, 0x1bc8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1bc896d0, 0x0, 0x0, 0x0}, v2_double = {0x1bc896d0, 0x0}, v16_int8 = {0xd0, 0x96, 0xc8, 0x1b, 0x0 <repeats 12 times>}, v8_int16 = {0x96d0, 0x1bc8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1bc896d0, 0x0, 0x0, 0x0}, v2_int64 = {0x1bc896d0, 0x0}, uint128 = 0x1bc896d0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xc9ac, 0xf444, 0x6209, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc9ac, 0xf444, 0x6209, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf444c9ac, 0x6209, 0x0, 0x0}, v2_double = {0x6209f444c9ac, 0x0}, v16_int8 = {0xac, 0xc9, 0x44, 0xf4, 0x9, 0x62, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xc9ac, 0xf444, 0x6209, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf444c9ac, 0x6209, 0x0, 0x0}, v2_int64 = {0x6209f444c9ac, 0x0}, uint128 = 0x6209f444c9ac}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x5e00, 0xffe1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e00, 0xffe1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffe15e00, 0x0, 0x0, 0x0}, v2_double = {0xffe15e00, 0x0}, v16_int8 = {0x0, 0x5e, 0xe1, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x5e00, 0xffe1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffe15e00, 0x0, 0x0, 0x0}, v2_int64 = {0xffe15e00, 0x0}, uint128 = 0xffe15e00}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x96d0, 0x1bc8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x96d0, 0x1bc8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1bc896d0, 0x0, 0x0, 0x0}, v2_double = {0x1bc896d0, 0x0}, v16_int8 = {0xd0, 0x96, 0xc8, 0x1b, 0x0 <repeats 12 times>}, v8_int16 = {0x96d0, 0x1bc8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1bc896d0, 0x0, 0x0, 0x0}, v2_int64 = {0x1bc896d0, 0x0}, uint128 = 0x1bc896d0}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x826, 0x1499, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x826, 0x1499, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x14990826, 0x0, 0x0, 0x0}, v2_double = {0x14990826, 0x0}, v16_int8 = {0x26, 0x8, 0x99, 0x14, 0x0 <repeats 12 times>}, v8_int16 = {0x826, 0x1499, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x14990826, 0x0, 0x0, 0x0}, v2_int64 = {0x14990826, 0x0}, uint128 = 0x14990826}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x620a, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x620a, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x620a, 0x0, 0x0}, v2_double = {0x620a00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0x62, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x620a, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x620a, 0x0, 0x0}, v2_int64 = {0x620a00000000, 0x0}, uint128 = 0x620a00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043450` and is now `0x555558042790`. `rdi` was `0x555558043450` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d10` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x5555558fd3b8` and is now `0x7c7f`. `rip` was `0x555555562ca9` and is now `0x555555562cae`. The instruction is 5 bytes long (`e8 79 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 75, line 125: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cae <main.main_Doors+35>:    call   0x55555556604a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb3     <main.main_Doors+40>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x555558042790` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x5555579562a0`. `rip` was `0x555555562cae` and is now `0x555555562cb3`. The instruction is 5 bytes long (`e8 97 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 75, line 126: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562cb3 <main.main_Doors+40>:    call   0x555555564f14 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1967b            104059               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb8     <main.main_Doors+45>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x9f80, 0xb28, 0x7f8a, 0x3fe2, 0xa3b4, 0x8ddd, 0x4baa, 0x3fe4}, v8_half = {0x9f80, 0xb28, 0x7f8a, 0x3fe2, 0xa3b4, 0x8ddd, 0x4baa, 0x3fe4}, v4_float = {0xb289f80, 0x3fe27f8a, 0x8ddda3b4, 0x3fe44baa}, v2_double = {0x3fe27f8a0b289f80, 0x3fe44baa8ddda3b4}, v16_int8 = {0x80, 0x9f, 0x28, 0xb, 0x8a, 0x7f, 0xe2, 0x3f, 0xb4, 0xa3, 0xdd, 0x8d, 0xaa, 0x4b, 0xe4, 0x3f}, v8_int16 = {0x9f80, 0xb28, 0x7f8a, 0x3fe2, 0xa3b4, 0x8ddd, 0x4baa, 0x3fe4}, v4_int32 = {0xb289f80, 0x3fe27f8a, 0x8ddda3b4, 0x3fe44baa}, v2_int64 = {0x3fe27f8a0b289f80, 0x3fe44baa8ddda3b4}, uint128 = 0x3fe44baa8ddda3b43fe27f8a0b289f80}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xa3b4, 0x8ddd, 0x4baa, 0x3fe4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa3b4, 0x8ddd, 0x4baa, 0x3fe4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x8ddda3b4, 0x3fe44baa, 0x0, 0x0}, v2_double = {0x3fe44baa8ddda3b4, 0x0}, v16_int8 = {0xb4, 0xa3, 0xdd, 0x8d, 0xaa, 0x4b, 0xe4, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xa3b4, 0x8ddd, 0x4baa, 0x3fe4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x8ddda3b4, 0x3fe44baa, 0x0, 0x0}, v2_int64 = {0x3fe44baa8ddda3b4, 0x0}, uint128 = 0x3fe44baa8ddda3b4}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x1967b`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562cb3` and is now `0x555555562cb8`. The instruction is 5 bytes long (`e8 5c 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 75, line 127: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Doors+45>:    jmp    0x555555562c3d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1967b            104059                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562cb8` and is now `0x555555562c3d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. Type:

```bash
(gdb) tbreak *main+180
(gdb) continue
(gdb) set $eflags &= ~0x40
(gdb) tbreak *main+182
(gdb) continue
```

#### Step 71 of 75, line 116: `call Use_Hand`

*use what is in front*

```text
(gdb) x/i $rip
=> 0x555555562c86 <main.main_Next+73>:    call   0x5555555631b3 <Use_Hand>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c8b
(gdb) continue
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x43000000         1124073472           * r11 0x5555579774f0     93825030124784         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x5555579772f8     93825030124280         r13 0x1                1                      fs     0x0                0
* rdi 0x555557979520     93825030133024         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c8b     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42f8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f80000, 0x0, 0x0, 0x0}, v2_double = {0x42f80000, 0x0}, v16_int8 = {0x0, 0x0, 0xf8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42f8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f80000, 0x0, 0x0, 0x0}, v2_int64 = {0x42f80000, 0x0}, uint128 = 0x42f80000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42900022, 0x0, 0x0, 0x0}, v2_double = {0x42900022, 0x0}, v16_int8 = {0x22, 0x0, 0x90, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42900022, 0x0, 0x0, 0x0}, v2_int64 = {0x42900022, 0x0}, uint128 = 0x42900022}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x5548, 0x43e9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5548, 0x43e9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43e95548, 0x0, 0x0, 0x0}, v2_double = {0x43e95548, 0x0}, v16_int8 = {0x48, 0x55, 0xe9, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x5548, 0x43e9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43e95548, 0x0, 0x0, 0x0}, v2_int64 = {0x43e95548, 0x0}, uint128 = 0x43e95548}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4450, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4450, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44500000, 0x0, 0x0, 0x0}, v2_double = {0x44500000, 0x0}, v16_int8 = {0x0, 0x0, 0x50, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4450, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44500000, 0x0, 0x0, 0x0}, v2_int64 = {0x44500000, 0x0}, uint128 = 0x44500000}
```

- **What:** It calls a function that we did not write: `Use_Hand`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x44` and is now `0x5555579772f8`. `rdi` was `0x45` and is now `0x555557979520`. `r10` was `0x5555556e2094` and is now `0x0`. `r11` was `0x5a` and is now `0x5555579774f0`. `rip` was `0x555555562c86` and is now `0x555555562c8b`. The instruction is 5 bytes long (`e8 28 05 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```bash
(gdb) tbreak *main+116
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+234
(gdb) continue
```

#### Step 72 of 75, line 129: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562cba <main.main_Close>:    call   0x555555564f22 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555562cbf
(gdb) continue
[LWP 104069 exited]
[LWP 104068 exited]
[LWP 104067 exited]
[LWP 104066 exited]
[LWP 104065 exited]
[LWP 104064 exited]
[LWP 104063 exited]
[LWP 104062 exited]
[LWP 104070 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a60     93824996248160         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cbf     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe5ac, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe5ac, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe5ac, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe5ac, 0x0}, v16_int8 = {0xac, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe5ac, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe5ac, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe5ac, 0x0}, uint128 = 0x7fffffffe5ac}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v8_half = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v4_float = {0x55975990, 0x5555, 0x55975e80, 0x5555}, v2_double = {0x555555975990, 0x555555975e80}, v16_int8 = {0x90, 0x59, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x80, 0x5e, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55975990, 0x5555, 0x55975e80, 0x5555}, v2_int64 = {0x555555975990, 0x555555975e80}, uint128 = 0x555555975e800000555555975990}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555976370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x63, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555976370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555976370}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v8_half = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_float = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_double = {0x555555970e60, 0x555555977110}, v16_int8 = {0x60, 0xe, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x71, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_int64 = {0x555555970e60, 0x555555977110}, uint128 = 0x5555559771100000555555970e60}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v8_half = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_float = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_double = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, v16_int8 = {0x10, 0x6c, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0xa0, 0xdd, 0xff, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_int32 = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_int64 = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, uint128 = 0x7ffff7ffdda000007ffff7fb6c10}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v8_half = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v4_float = {0x55977660, 0x5555, 0x55977cc0, 0x5555}, v2_double = {0x555555977660, 0x555555977cc0}, v16_int8 = {0x60, 0x76, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x7c, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55977660, 0x5555, 0x55977cc0, 0x5555}, v2_int64 = {0x555555977660, 0x555555977cc0}, uint128 = 0x555555977cc00000555555977660}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v8_half = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_float = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_double = {0x555555970e60, 0x555555977110}, v16_int8 = {0x60, 0xe, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x71, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_int64 = {0x555555970e60, 0x555555977110}, uint128 = 0x5555559771100000555555970e60}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555976370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x63, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555976370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555976370}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x1967b` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a60`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x7e` and is now `0x0`. `rip` was `0x555555562cba` and is now `0x555555562cbf`. The instruction is 5 bytes long (`e8 63 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 75, line 131: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562cbf <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a60     93824996248160         r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cc1     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562cbf` and is now `0x555555562cc1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 75, line 132: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562cc1 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a60     93824996248160         r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7d8     0x7fffffffe7d8       * rip    0x555555562cc5     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7e8:    0x00007fffffffe908    0x00000001ffffe918
0x7fffffffe7f8:    0x0000555555562bd0    0x00007fffffffe830
0x7fffffffe808:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe7d0`. The processor calculates 0x7fffffffe7d0 + 8 = 0x7fffffffe7d8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7d0` and is now `0x7fffffffe7d8`. `rip` was `0x555555562cc1` and is now `0x555555562cc5`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 75 of 75, line 133: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562cc5 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a60     93824996248160         r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
0x7fffffffe810:    0x0000000000000000    0x10d300ca241df252
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7e0`. `rip` was `0x555555562cc5` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7d8`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**This page shows the steps 37 to 75 of the 75 steps of `doors`.** You find all of them in the extra book [62-doors.pdf](../textbook/steps/62-doors.pdf).

---

## More Programs

The extra book [62-doors.pdf](../textbook/steps/62-doors.pdf) shows the steps of the other programs of this chapter, too: `broken` (73), `finder` (126), `fixed` (75), `open` (84), `remote` (146), `warning` (98).

[Back to Week 89](WEEK089.md)
