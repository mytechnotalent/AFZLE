# Week 79a: Every Line and Every Step in GDB

This is the second notebook of [Week 79](WEEK079.md), *The Map: From Above and Standing Up in 3D*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 78a](../WEEK078/WEEK078a.md) has stopped. There you also find the source code of `above`, and the way into `gdb`.

#### Step 87 of 123, line 63: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x17f44b]        # 0x5555556e202b
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562be0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 67.2 + 40 = 107.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 58 05 4b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 88 of 123, line 64: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562be0 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562be4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** It makes a whole number from the float 107.2. It rounds to the nearest whole number, and `eax` becomes 107.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 123, line 65: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562be4 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x17f447]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bec     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b33333, 0x0, 0x0, 0x0}, v2_double = {0x42b33333, 0x0}, v16_int8 = {0x33, 0x33, 0xb3, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b33333, 0x0, 0x0, 0x0}, v2_int64 = {0x42b33333, 0x0}, uint128 = 0x42b33333}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 256 × 0.35 = 89.6. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562bec`. The instruction is 8 bytes long (`f3 0f 59 0d 47 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 90 of 123, line 66: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e202f
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bf4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf4`. The instruction is 8 bytes long (`f3 0f 10 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 91 of 123, line 67: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bf8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43913333, 0x0, 0x0, 0x0}, v2_double = {0x43913333, 0x0}, v16_int8 = {0x33, 0x33, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43913333, 0x0, 0x0, 0x0}, v2_int64 = {0x43913333, 0x0}, uint128 = 0x43913333}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b33333, 0x0, 0x0, 0x0}, v2_double = {0x42b33333, 0x0}, v16_int8 = {0x33, 0x33, 0xb3, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b33333, 0x0, 0x0, 0x0}, v2_int64 = {0x42b33333, 0x0}, uint128 = 0x42b33333}
```

- **What:** It calculates with the lowest float of each register: 380 − 89.6 = 290.4. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 123, line 68: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184       * r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bfd     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43913333, 0x0, 0x0, 0x0}, v2_double = {0x43913333, 0x0}, v16_int8 = {0x33, 0x33, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43913333, 0x0, 0x0, 0x0}, v2_int64 = {0x43913333, 0x0}, uint128 = 0x43913333}
```

- **What:** It makes a whole number from the float 290.4. It rounds to the nearest whole number, and `r10d` becomes 290.
- **Registers:**  `r10` was `0x14f` and is now `0x122`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 123, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c29     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c29`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe778` and is now `0x7fffffffe780`. `rip` was `0x555555562bfd` and is now `0x555555562c29`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe778`. There stood `29 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 94 of 123, line 93: `mov r11d, GREEN`

*expect a wall*

```text
(gdb) x/i $rip
=> 0x555555562c29 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+43>:    mov    r11d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c2f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff88ff39` into `r11d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c29` and is now `0x555555562c2f`. The instruction is 6 bytes long (`41 bb 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 123, line 94: `mov r9d, GRAY`

*color of an open line*

```text
(gdb) x/i $rip
=> 0x555555562c2f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+49>:    mov    r9d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c35     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff5a5446` into `r9d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c35`. The instruction is 6 bytes long (`41 b9 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 123, line 95: `cmp qword [rbx+Line.back], 0`

*is there a room behind it?*

```text
(gdb) x/i $rip
=> 0x555555562c35 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+55>:    cmp    QWORD PTR [rbx+0x28],0x0
(gdb) x/8xb 0x555557978648
0x555557978648:    0x00    0x75    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c3a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/8xb 0x555557978648
0x555557978648:    0x00    0x75    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978620`. It calculates `rbx+0x28` and gets `0x555557978648`. `cmp` compares the memory at `[rbx+Line.back]`, which holds `0x555557977500`, with the number `0`. Secretly it subtracts: 0x555557977500 − 0 = 0x555557977500. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`48 83 7b 28 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978648`: `00 75 97 57 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555557977500`.

#### Step 97 of 123, line 96: `cmovne r11d, r9d`

*if so, one can look through*

```text
(gdb) x/i $rip
=> 0x555555562c3a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+60>:    cmovne r11d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                  * r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c3e     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is yes, so it copies `0xff5a5446` (with a sign that is -10857402) from `r9d` into `r11d`.
- **Registers:**  `r11` was `0xff88ff39` and is now `0xff5a5446`. `rip` was `0x555555562c3a` and is now `0x555555562c3e`. The instruction is 4 bytes long (`45 0f 45 d9`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 123, line 97: `mov edi, r12d`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x555555562c3e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+64>:    mov    edi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
* rdi 0x6b               107                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c41     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r12d` into `edi`. The number is 107 (in hex `0x6b`). Before, `edi` held `0x57978620`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555557978620` and is now `0x6b`. `rip` was `0x555555562c3e` and is now `0x555555562c41`. The instruction is 3 bytes long (`44 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 123, line 98: `mov esi, r13d`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x555555562c41 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+67>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
* rsi 0x14f              335                    r13 0x14f              335                    fs     0x0                0
  rdi 0x6b               107                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c44     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is 335 (in hex `0x14f`). Before, `esi` held `0x58043410`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555558043410` and is now `0x14f`. `rip` was `0x555555562c41` and is now `0x555555562c44`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 123, line 99: `mov edx, eax`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x555555562c44 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+70>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
* rdx 0x6b               107                    r12 0x6b               107                    es     0x0                0
  rsi 0x14f              335                    r13 0x14f              335                    fs     0x0                0
  rdi 0x6b               107                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c46     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 107 (in hex `0x6b`). Before, `edx` held `0x55905e88`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905e88` and is now `0x6b`. `rip` was `0x555555562c44` and is now `0x555555562c46`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 123, line 100: `mov ecx, r10d`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x555555562c46 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+72>:    mov    ecx,r10d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
* rcx 0x122              290                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x6b               107                    r12 0x6b               107                    es     0x0                0
  rsi 0x14f              335                    r13 0x14f              335                    fs     0x0                0
  rdi 0x6b               107                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c49     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `ecx`. The number is 290 (in hex `0x122`). Before, `ecx` held 255 (in hex `0xff`). That old number is gone now. `r10d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xff` and is now `0x122`. `rip` was `0x555555562c46` and is now `0x555555562c49`. The instruction is 3 bytes long (`44 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 123, line 101: `mov r8d, r11d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c49 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+75>:    mov    r8d,r11d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0x122              290                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x6b               107                    r12 0x6b               107                    es     0x0                0
  rsi 0x14f              335                    r13 0x14f              335                    fs     0x0                0
  rdi 0x6b               107                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c4c     <Draw_Flat_Line.Dra…   gs_base 0x0                0
* r8  0xff5a5446         4284109894             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r11d` into `r8d`. The number is `0xff5a5446` (with a sign that is -10857402). Before, `r8d` held `0x580a4cd0`. That old number is gone now. `r11d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4cd0` and is now `0xff5a5446`. `rip` was `0x555555562c49` and is now `0x555555562c4c`. The instruction is 3 bytes long (`45 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 123, line 102: `call DrawLine wrt ..plt`

*draw the line*

```text
(gdb) x/i $rip
=> 0x555555562c4c <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+78>:    call   0x555555619a60 <DrawLine>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555562c51
(gdb) continue
(gdb) info registers
* rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
* rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
* rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
* rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
* rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c51     <Draw_Flat_Line.Dra…   gs_base 0x0                0
* r8  0x5555580a4cd0     93825037651152       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43910000, 0x0, 0x0, 0x0}, v2_double = {0x43910000, 0x0}, v16_int8 = {0x0, 0x0, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43910000, 0x0, 0x0, 0x0}, v2_int64 = {0x43910000, 0x0}, uint128 = 0x43910000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
```

- **What:** It calls a function that we did not write: `DrawLine wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6b` and is now `0x555555905e88`. `rcx` was `0x122` and is now `0xff`. `rdx` was `0x6b` and is now `0x555555905e88`. `rsi` was `0x14f` and is now `0x555558043410`. `rdi` was `0x6b` and is now `0x555558043410`. `r8` was `0xff5a5446` and is now `0x5555580a4cd0`. `rip` was `0x555555562c4c` and is now `0x555555562c51`. The instruction is 5 bytes long (`e8 0f 6e 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 104 of 123, line 104: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c51 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600       * r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe788     0x7fffffffe788       * rip    0x555555562c53     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe780` becomes `0x7fffffffe788`.
- **Registers:**  `rsp` was `0x7fffffffe780` and is now `0x7fffffffe788`. `r13` was `0x14f` and is now `0x1`. `rip` was `0x555555562c51` and is now `0x555555562c53`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe780`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 105 of 123, line 105: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c53 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+2>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c55     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: 74 (in hex `0x4a`). Then `rsp` becomes 8 larger: `0x7fffffffe788` becomes `0x7fffffffe790`.
- **Registers:**  `rsp` was `0x7fffffffe788` and is now `0x7fffffffe790`. `r12` was `0x6b` and is now `0x4a`. `rip` was `0x555555562c53` and is now `0x555555562c55`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe788`. There stood `4a 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 106 of 123, line 106: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c55 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe798     0x7fffffffe798       * rip    0x555555562c56     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x555557978620`. Then `rsp` becomes 8 larger: `0x7fffffffe790` becomes `0x7fffffffe798`.
- **Registers:**  `rsp` was `0x7fffffffe790` and is now `0x7fffffffe798`. `rip` was `0x555555562c55` and is now `0x555555562c56`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe790`. There stood `20 86 97 57 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 107 of 123, line 107: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562c56 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c74     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c74`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe798` and is now `0x7fffffffe7a0`. `rip` was `0x555555562c56` and is now `0x555555562c74`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe798`. There stood `74 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 108 of 123, line 127: `add rbx, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x555555562c74 <Draw_All_Lines.Draw_All_Lines_Next+8>:    add    rbx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
* rbx 0x555557978650     93825030129232         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c78     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rbx` held `0x555557978620`. The processor calculates 0x555557978620 + 48 = 0x555557978650 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555557978620` and is now `0x555557978650`. `rip` was `0x555555562c74` and is now `0x555555562c78`. The instruction is 4 bytes long (`48 83 c3 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 123, line 128: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c78 <Draw_All_Lines.Draw_All_Lines_Next+12>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978650     93825030129232         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x49               73                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c7b     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `r12d` held 74 (in hex `0x4a`). `dec` subtracts 1, and now it holds 73 (in hex `0x49`).
- **Registers:**  `r12` was `0x4a` and is now `0x49`. `rip` was `0x555555562c78` and is now `0x555555562c7b`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 123, line 129: `jnz .Draw_All_Lines_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7b <Draw_All_Lines.Draw_All_Lines_Next+15>:    jne    0x555555562c6c <Draw_All_Lines.Draw_All_Lines_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978650     93825030129232         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x49               73                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6c     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_All_Lines_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562c6c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-8
(gdb) continue
```

#### Step 111 of 123, line 131: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c7d <Draw_All_Lines.Draw_All_Lines_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557979400     93825030132736         r10 0x16               22                     ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x0                0                      es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a8     0x7fffffffe7a8       * rip    0x555555562c81     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held `0x7fffffffe7a0`. The processor calculates 0x7fffffffe7a0 + 8 = 0x7fffffffe7a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7a0` and is now `0x7fffffffe7a8`. `rip` was `0x555555562c7d` and is now `0x555555562c81`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 112 of 123, line 132: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c81 <Draw_All_Lines.Draw_All_Lines_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557979400     93825030132736         r10 0x16               22                     ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c83     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe8f8`. Then `rsp` becomes 8 larger: `0x7fffffffe7a8` becomes `0x7fffffffe7b0`.
- **Registers:**  `rsp` was `0x7fffffffe7a8` and is now `0x7fffffffe7b0`. `r12` was `0x0` and is now `0x7fffffffe8f8`. `rip` was `0x555555562c81` and is now `0x555555562c83`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7a8`. There stood `f8 e8 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 113 of 123, line 133: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c83 <Draw_All_Lines.Draw_All_Lines_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
* rbx 0x0                0                      r10 0x16               22                     ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b8     0x7fffffffe7b8       * rip    0x555555562c84     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
0x7fffffffe7e8:    0x0000555555562c85    0x00007fffffffe820
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe7b0` becomes `0x7fffffffe7b8`.
- **Registers:**  `rbx` was `0x555557979400` and is now `0x0`. `rsp` was `0x7fffffffe7b0` and is now `0x7fffffffe7b8`. `rip` was `0x555555562c83` and is now `0x555555562c84`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 114 of 123, line 134: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562c84 <Draw_All_Lines.Draw_All_Lines_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x0                0                      r10 0x16               22                     ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cbb     <main.main_Next+14>   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562cbb`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7b8` and is now `0x7fffffffe7c0`. `rip` was `0x555555562c84` and is now `0x555555562cbb`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7b8`. There stood `bb 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 115 of 123, line 158: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562cbb <main.main_Next+14>:    call   0x555555564f14 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1854b            99659                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cc0     <main.main_Next+19>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xcb3a, 0x33b5, 0xd90f, 0x403b, 0xb58f, 0xa33, 0x44d1, 0x403c}, v8_half = {0xcb3a, 0x33b5, 0xd90f, 0x403b, 0xb58f, 0xa33, 0x44d1, 0x403c}, v4_float = {0x33b5cb3a, 0x403bd90f, 0xa33b58f, 0x403c44d1}, v2_double = {0x403bd90f33b5cb3a, 0x403c44d10a33b58f}, v16_int8 = {0x3a, 0xcb, 0xb5, 0x33, 0xf, 0xd9, 0x3b, 0x40, 0x8f, 0xb5, 0x33, 0xa, 0xd1, 0x44, 0x3c, 0x40}, v8_int16 = {0xcb3a, 0x33b5, 0xd90f, 0x403b, 0xb58f, 0xa33, 0x44d1, 0x403c}, v4_int32 = {0x33b5cb3a, 0x403bd90f, 0xa33b58f, 0x403c44d1}, v2_int64 = {0x403bd90f33b5cb3a, 0x403c44d10a33b58f}, uint128 = 0x403c44d10a33b58f403bd90f33b5cb3a}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb58f, 0xa33, 0x44d1, 0x403c, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb58f, 0xa33, 0x44d1, 0x403c, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa33b58f, 0x403c44d1, 0x0, 0x0}, v2_double = {0x403c44d10a33b58f, 0x0}, v16_int8 = {0x8f, 0xb5, 0x33, 0xa, 0xd1, 0x44, 0x3c, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb58f, 0xa33, 0x44d1, 0x403c, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa33b58f, 0x403c44d1, 0x0, 0x0}, v2_int64 = {0x403c44d10a33b58f, 0x0}, uint128 = 0x403c44d10a33b58f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810, 0x810d, 0x10d1}, v8_half = {0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810, 0x810d, 0x10d1}, v4_float = {0xefa68e00, 0xd1810d1, 0x1810d181, 0x10d1810d}, v2_double = {0xd1810d1efa68e00, 0x10d1810d1810d181}, v16_int8 = {0x0, 0x8e, 0xa6, 0xef, 0xd1, 0x10, 0x18, 0xd, 0x81, 0xd1, 0x10, 0x18, 0xd, 0x81, 0xd1, 0x10}, v8_int16 = {0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810, 0x810d, 0x10d1}, v4_int32 = {0xefa68e00, 0xd1810d1, 0x1810d181, 0x10d1810d}, v2_int64 = {0xd1810d1efa68e00, 0x10d1810d1810d181}, uint128 = 0x10d1810d1810d1810d1810d1efa68e00}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1a30, 0xa302, 0x3021, 0x21a, 0x21a3, 0x1a30, 0xa302, 0x3021}, v8_half = {0x1a30, 0xa302, 0x3021, 0x21a, 0x21a3, 0x1a30, 0xa302, 0x3021}, v4_float = {0xa3021a30, 0x21a3021, 0x1a3021a3, 0x3021a302}, v2_double = {0x21a3021a3021a30, 0x3021a3021a3021a3}, v16_int8 = {0x30, 0x1a, 0x2, 0xa3, 0x21, 0x30, 0x1a, 0x2, 0xa3, 0x21, 0x30, 0x1a, 0x2, 0xa3, 0x21, 0x30}, v8_int16 = {0x1a30, 0xa302, 0x3021, 0x21a, 0x21a3, 0x1a30, 0xa302, 0x3021}, v4_int32 = {0xa3021a30, 0x21a3021, 0x1a3021a3, 0x3021a302}, v2_int64 = {0x21a3021a3021a30, 0x3021a3021a3021a3}, uint128 = 0x3021a3021a3021a3021a3021a3021a30}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xda30, 0x1c00, 0x34d, 0x21a3, 0x1a30, 0xa302, 0x3021, 0x21a}, v8_half = {0xda30, 0x1c00, 0x34d, 0x21a3, 0x1a30, 0xa302, 0x3021, 0x21a}, v4_float = {0x1c00da30, 0x21a3034d, 0xa3021a30, 0x21a3021}, v2_double = {0x21a3034d1c00da30, 0x21a3021a3021a30}, v16_int8 = {0x30, 0xda, 0x0, 0x1c, 0x4d, 0x3, 0xa3, 0x21, 0x30, 0x1a, 0x2, 0xa3, 0x21, 0x30, 0x1a, 0x2}, v8_int16 = {0xda30, 0x1c00, 0x34d, 0x21a3, 0x1a30, 0xa302, 0x3021, 0x21a}, v4_int32 = {0x1c00da30, 0x21a3034d, 0xa3021a30, 0x21a3021}, v2_int64 = {0x21a3034d1c00da30, 0x21a3021a3021a30}, uint128 = 0x21a3021a3021a3021a3034d1c00da30}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x2, 0x45ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2, 0x45ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x45ac0002, 0x0, 0x0, 0x0}, v2_double = {0x45ac0002, 0x0}, v16_int8 = {0x2, 0x0, 0xac, 0x45, 0x0 <repeats 12 times>}, v8_int16 = {0x2, 0x45ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x45ac0002, 0x0, 0x0, 0x0}, v2_int64 = {0x45ac0002, 0x0}, uint128 = 0x45ac0002}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0xbf00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf000000, 0x0, 0x0, 0x0}, v2_double = {0xbf000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf000000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf000000, 0x0}, uint128 = 0xbf000000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0xff80, 0xbeff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff80, 0xbeff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeffff80, 0x0, 0x0, 0x0}, v2_double = {0xbeffff80, 0x0}, v16_int8 = {0x80, 0xff, 0xff, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0xff80, 0xbeff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeffff80, 0x0, 0x0, 0x0}, v2_int64 = {0xbeffff80, 0x0}, uint128 = 0xbeffff80}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x3680, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3680, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x36800000, 0x0, 0x0, 0x0}, v2_double = {0x36800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x36, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3680, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x36800000, 0x0, 0x0, 0x0}, v2_int64 = {0x36800000, 0x0}, uint128 = 0x36800000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905e88` and is now `0x0`. `rcx` was `0xff` and is now `0x1854b`. `rdx` was `0x555555905e88` and is now `0x1`. `rsi` was `0x555558043410` and is now `0x0`. `rdi` was `0x555558043410` and is now `0x55555596bd00`. `r8` was `0x5555580a4cd0` and is now `0x0`. `r9` was `0xff5a5446` and is now `0x0`. `r10` was `0x16` and is now `0x0`. `r11` was `0xff88ff39` and is now `0x7ffff7d00740`. `rip` was `0x555555562cbb` and is now `0x555555562cc0`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 116 of 123, line 159: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562cc0 <main.main_Next+19>:    jmp    0x555555562cad <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1854b            99659                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cad     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562cc0` and is now `0x555555562cad`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 123, line 154: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562cad <main.main_Next>:    call   0x555555564ed5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x1854b            99659                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cb2     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562cad` and is now `0x555555562cb2`. The instruction is 5 bytes long (`e8 23 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 118 of 123, line 155: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562cb2 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x1854b            99659                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cb4     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cb2` and is now `0x555555562cb4`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 123, line 156: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562cb4 <main.main_Next+7>:    je     0x555555562cc2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x1854b            99659                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cc2     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cb4` and is now `0x555555562cc2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 123, line 161: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562cc2 <main.main_Close>:    call   0x555555564f22 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 24 at 0x555555562cc7
(gdb) continue
[LWP 99682 exited]
[LWP 99681 exited]
[LWP 99680 exited]
[LWP 99679 exited]
[LWP 99675 exited]
[LWP 99676 exited]
[LWP 99677 exited]
[LWP 99678 exited]
[LWP 99683 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a40     93824996248128         r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cc7     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe59c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe59c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe59c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe59c, 0x0}, v16_int8 = {0x9c, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe59c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe59c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe59c, 0x0}, uint128 = 0x7fffffffe59c}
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
- **Registers:**  `rcx` was `0x1854b` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a40`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x55555596bd00` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562cc2` and is now `0x555555562cc7`. The instruction is 5 bytes long (`e8 5b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 121 of 123, line 163: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cc9     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562cc7` and is now `0x555555562cc9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 123, line 164: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562cc9 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x555555562ccd     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
0x7fffffffe7e8:    0x0000555555562c85    0x00007fffffffe820
0x7fffffffe7f8:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held `0x7fffffffe7c0`. The processor calculates 0x7fffffffe7c0 + 8 = 0x7fffffffe7c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7c0` and is now `0x7fffffffe7c8`. `rip` was `0x555555562cc9` and is now `0x555555562ccd`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 123 of 123, line 165: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562ccd <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
0x7fffffffe800:    0x0000000000000000    0x54a1e20ebb82e70b
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7d0`. `rip` was `0x555555562ccd` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7c8`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `things.asm`: the source code

```nasm
;
; FILE: things.asm
;
; DESCRIPTION:
; Solution: the map with all its things.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawLine                                                 ; draws a line
extern DrawRectangle                                            ; draws a filled box
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_List                                               ; all things that the map asks for
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Map", 0                                            ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Left_Edge:
  dd        40.0                                                ; pixels free on the left
Lower_Edge:
  dd        380.0                                               ; here Y is 0
Small:
  dd        0.35                                                ; pixels for one unit of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds a place of the map on the screen.
;
; @details North is up, as in the editor.
;
; @param   xmm0  X on the map
; @param   xmm1  Y on the map
; @retval  eax  X on the screen, r10d Y on the screen
;
Flat_Place:
.Flat_Place_Start:
  mulss     xmm0, [Small]                                       ; make it smaller
  addss     xmm0, [Left_Edge]                                   ; leave some room
  cvtss2si  eax, xmm0                                           ; X as a whole number
  mulss     xmm1, [Small]                                       ; make it smaller
  movss     xmm0, [Lower_Edge]                                  ; load the lower edge
  subss     xmm0, xmm1                                          ; the screen counts down
  cvtss2si  r10d, xmm0                                          ; Y as a whole number
  ret                                                           ; return to caller

;
; @brief   Draws one line of the map from above.
;
; @details A line with only one side is a wall.
;
; @param   rdi  address of the line
; @retval  None
;
Draw_Flat_Line:
.Draw_Flat_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rdi                                            ; keep the line
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  call      Flat_Place                                          ; where is it on the screen?
  mov       r12d, eax                                           ; keep X
  mov       r13d, r10d                                          ; keep Y
  movss     xmm0, [rbx+Line.x2]                                 ; load X of the end
  movss     xmm1, [rbx+Line.y2]                                 ; load Y of the end
  call      Flat_Place                                          ; where is it on the screen?
  mov       r11d, GREEN                                         ; expect a wall
  mov       r9d, GRAY                                           ; color of an open line
  cmp       qword [rbx+Line.back], 0                            ; is there a room behind it?
  cmovne    r11d, r9d                                           ; if so, one can look through
  mov       edi, r12d                                           ; load X of the start
  mov       esi, r13d                                           ; load Y of the start
  mov       edx, eax                                            ; load X of the end
  mov       ecx, r10d                                           ; load Y of the end
  mov       r8d, r11d                                           ; the color is place 5
  call      DrawLine wrt ..plt                                  ; draw the line
.Draw_Flat_Line_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws every line of the map.
;
; @details The list knows where they are and how many.
;
; @param   None
; @retval  None
;
Draw_All_Lines:
.Draw_All_Lines_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Draw_All_Lines_Next:
  mov       rdi, rbx                                            ; load the line
  call      Draw_Flat_Line                                      ; draw it
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Draw_All_Lines_Next                                ; repeat for all
.Draw_All_Lines_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws a point for each thing.
;
; @details The start of the player is green, enemies are red.
;
; @param   None
; @retval  None
;
Draw_All_Places:
.Draw_All_Places_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, [Place_List+List.items]                        ; begin with the first thing
  mov       r12d, [Place_List+List.count]                       ; load the number of things
.Draw_All_Places_Next:
  movss     xmm0, [rbx+Place.x]                                 ; load X
  movss     xmm1, [rbx+Place.y]                                 ; load Y
  call      Flat_Place                                          ; where is it on the screen?
  mov       r11d, WHITE                                         ; expect an item
  mov       r9d, GREEN                                          ; color of the player
  cmp       dword [rbx+Place.type], 1                           ; is it the start of the player?
  cmove     r11d, r9d                                           ; if so, it is green
  mov       r9d, RED                                            ; color of the enemies
  cmp       dword [rbx+Place.type], 3004                        ; is it a soldier?
  cmove     r11d, r9d                                           ; if so, it is red
  cmp       dword [rbx+Place.type], 3001                        ; is it an imp?
  cmove     r11d, r9d                                           ; if so, it is red
  lea       edi, [rax-3]                                        ; its left edge
  lea       esi, [r10-3]                                        ; its top edge
  mov       edx, 6                                              ; load the width
  mov       ecx, 6                                              ; load the height
  mov       r8d, r11d                                           ; the color is place 5
  call      DrawRectangle wrt ..plt                             ; draw the point
  add       rbx, Place_size                                     ; go to the next thing
  dec       r12d                                                ; one less to do
  jnz       .Draw_All_Places_Next                               ; repeat for all
.Draw_All_Places_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the map and what stands on it.
;
; @details The type of a thing is a number that the editor knows, too.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rdi, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Draw_All_Lines                                      ; draw all lines
  call      Draw_All_Places                                     ; draw all things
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
| 16       | `extern Add_Wad`                                          | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawLine`                                         | `DrawLine` is not in this file. The linker finds it in a library. |
| 19       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 20       | `extern Line_List`                                        | `Line_List` is not in this file. The linker finds it in a library. |
| 21       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 22       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 24       | `extern Place_List`                                       | `Place_List` is not in this file. The linker finds it in a library. |
| 25       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 27       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 33       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 35       | `db "Map", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 37       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 39       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `Left_Edge:`                                              | A name for the memory that follows. In the code, `Left_Edge` is the address of its first byte, and `[Left_Edge]` is what lies there. |
| 41       | `dd 40.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 42       | `Lower_Edge:`                                             | A name for the memory that follows. In the code, `Lower_Edge` is the address of its first byte, and `[Lower_Edge]` is what lies there. |
| 43       | `dd 380.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 44       | `Small:`                                                  | A name for the memory that follows. In the code, `Small` is the address of its first byte, and `[Small]` is what lies there. |
| 45       | `dd 0.35`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 51       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 62       | `Flat_Place:`                                             | The function `Flat_Place` begins here. What it does: Finds a place of the map on the screen. |
| 63       | `.Flat_Place_Start:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Flat_Place_Start`. |
| 64       | `mulss xmm0, [Small]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Small`. These are floats. The result stays in `xmm0`. No flag changes. |
| 65       | `addss xmm0, [Left_Edge]`                                 | It adds the number in memory at the place that is called `Left_Edge` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 66       | `cvtss2si eax, xmm0`                                      | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `eax`. No flag changes. |
| 67       | `mulss xmm1, [Small]`                                     | It multiplies `xmm1` by the number in memory at the place that is called `Small`. These are floats. The result stays in `xmm1`. No flag changes. |
| 68       | `movss xmm0, [Lower_Edge]`                                | It reads a float (4 bytes) from the memory at the place that is called `Lower_Edge` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 69       | `subss xmm0, xmm1`                                        | It subtracts the number in `xmm1` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 70       | `cvtss2si r10d, xmm0`                                     | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `r10d`. No flag changes. |
| 71       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 81       | `Draw_Flat_Line:`                                         | The function `Draw_Flat_Line` begins here. What it does: Draws one line of the map from above. |
| 82       | `.Draw_Flat_Line_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Flat_Line_Push_Registers`. |
| 83       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 85       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 86       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 87       | `movss xmm0, [rbx+Line.x1]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.x1` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 88       | `movss xmm1, [rbx+Line.y1]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.y1` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 89       | `call Flat_Place`                                         | It calls the function `Flat_Place`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Flat_Place`. When `Flat_Place` is done, its `ret` comes back to the next line. What `Flat_Place` does: Finds a place of the map on the screen. |
| 90       | `mov r12d, eax`                                           | It copies the number in `eax` into `r12d`. `eax` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 91       | `mov r13d, r10d`                                          | It copies the number in `r10d` into `r13d`. `r10d` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 92       | `movss xmm0, [rbx+Line.x2]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.x2` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 93       | `movss xmm1, [rbx+Line.y2]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.y2` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 94       | `call Flat_Place`                                         | It calls the function `Flat_Place`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Flat_Place`. When `Flat_Place` is done, its `ret` comes back to the next line. What `Flat_Place` does: Finds a place of the map on the screen. |
| 95       | `mov r11d, GREEN`                                         | It puts the number `GREEN` (that is 0xFF88FF39) into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 96       | `mov r9d, GRAY`                                           | It puts the number `GRAY` (that is 0xFF5A5446) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 97       | `cmp qword [rbx+Line.back], 0`                            | It compares the number in memory at the address in `rbx` plus the distance of the field `Line.back` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 98       | `cmovne r11d, r9d`                                        | It copies the number in `r9d` into `r11d`, but only if the two numbers were different (ZF is 0). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 99       | `mov edi, r12d`                                           | It copies the number in `r12d` into `edi`. `r12d` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 100      | `mov esi, r13d`                                           | It copies the number in `r13d` into `esi`. `r13d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 101      | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 102      | `mov ecx, r10d`                                           | It copies the number in `r10d` into `ecx`. `r10d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 103      | `mov r8d, r11d`                                           | It copies the number in `r11d` into `r8d`. `r11d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 104      | `call DrawLine wrt ..plt`                                 | It calls the function `DrawLine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawLine`. When `DrawLine` is done, its `ret` comes back to the next line. What `DrawLine` does: draws a line. The words `wrt ..plt` let the linker find it in a library. |
| 105      | `.Draw_Flat_Line_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Flat_Line_Pop_Registers`. |
| 106      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 108      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 119      | `Draw_All_Lines:`                                         | The function `Draw_All_Lines` begins here. What it does: Draws every line of the map. |
| 120      | `.Draw_All_Lines_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Push_Registers`. |
| 121      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 122      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 123      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 124      | `mov rbx, [Line_List+List.items]`                         | It goes to the memory at the address of `Line_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 125      | `mov r12d, [Line_List+List.count]`                        | It goes to the memory at the address of `Line_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 126      | `.Draw_All_Lines_Next:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Next`. |
| 127      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 128      | `call Draw_Flat_Line`                                     | It calls the function `Draw_Flat_Line`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Flat_Line`. When `Draw_Flat_Line` is done, its `ret` comes back to the next line. What `Draw_Flat_Line` does: Draws one line of the map from above. |
| 129      | `add rbx, Line_size`                                      | It adds the number `Line_size` (the bytes of one whole `Line`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 130      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 131      | `jnz .Draw_All_Lines_Next`                                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_All_Lines_Next`. If no, it simply goes on with the next line. |
| 132      | `.Draw_All_Lines_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Pop_Registers`. |
| 133      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 134      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 135      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 136      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 146      | `Draw_All_Places:`                                        | The function `Draw_All_Places` begins here. What it does: Draws a point for each thing. |
| 147      | `.Draw_All_Places_Push_Registers:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Places_Push_Registers`. |
| 148      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 149      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 150      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 151      | `mov rbx, [Place_List+List.items]`                        | It goes to the memory at the address of `Place_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 152      | `mov r12d, [Place_List+List.count]`                       | It goes to the memory at the address of `Place_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 153      | `.Draw_All_Places_Next:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Places_Next`. |
| 154      | `movss xmm0, [rbx+Place.x]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Place.x` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 155      | `movss xmm1, [rbx+Place.y]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Place.y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 156      | `call Flat_Place`                                         | It calls the function `Flat_Place`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Flat_Place`. When `Flat_Place` is done, its `ret` comes back to the next line. What `Flat_Place` does: Finds a place of the map on the screen. |
| 157      | `mov r11d, WHITE`                                         | It puts the number `WHITE` (that is 0xFFEEF0EB) into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 158      | `mov r9d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 159      | `cmp dword [rbx+Place.type], 1`                           | It compares the number in memory at the address in `rbx` plus the distance of the field `Place.type` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 160      | `cmove r11d, r9d`                                         | It copies the number in `r9d` into `r11d`, but only if both numbers were equal (ZF is 1). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 161      | `mov r9d, RED`                                            | It puts the number `RED` (that is 0xFF3C28E6) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 162      | `cmp dword [rbx+Place.type], 3004`                        | It compares the number in memory at the address in `rbx` plus the distance of the field `Place.type` (4 bytes) with the number 3004. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 163      | `cmove r11d, r9d`                                         | It copies the number in `r9d` into `r11d`, but only if both numbers were equal (ZF is 1). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 164      | `cmp dword [rbx+Place.type], 3001`                        | It compares the number in memory at the address in `rbx` plus the distance of the field `Place.type` (4 bytes) with the number 3001. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 165      | `cmove r11d, r9d`                                         | It copies the number in `r9d` into `r11d`, but only if both numbers were equal (ZF is 1). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 166      | `lea edi, [rax-3]`                                        | It works out the address in `rax` minus 3 and puts this address into `edi`. It only calculates: it does not read the memory. No flag changes. |
| 167      | `lea esi, [r10-3]`                                        | It works out the address in `r10` minus 3 and puts this address into `esi`. It only calculates: it does not read the memory. No flag changes. |
| 168      | `mov edx, 6`                                              | It puts the number 6 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 169      | `mov ecx, 6`                                              | It puts the number 6 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 170      | `mov r8d, r11d`                                           | It copies the number in `r11d` into `r8d`. `r11d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 171      | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 172      | `add rbx, Place_size`                                     | It adds the number `Place_size` (the bytes of one whole `Place`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 173      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 174      | `jnz .Draw_All_Places_Next`                               | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_All_Places_Next`. If no, it simply goes on with the next line. |
| 175      | `.Draw_All_Places_Pop_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Places_Pop_Registers`. |
| 176      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 177      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 178      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 179      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 189      | `main:`                                                   | The function `main` begins here. What it does: Shows the map and what stands on it. |
| 190      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 191      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 192      | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 193      | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 194      | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 195      | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 196      | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 197      | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 198      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 199      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 200      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 201      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 202      | `call Draw_All_Lines`                                     | It calls the function `Draw_All_Lines`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_All_Lines`. When `Draw_All_Lines` is done, its `ret` comes back to the next line. What `Draw_All_Lines` does: Draws every line of the map. |
| 203      | `call Draw_All_Places`                                    | It calls the function `Draw_All_Places`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_All_Places`. When `Draw_All_Places` is done, its `ret` comes back to the next line. What `Draw_All_Places` does: Draws a point for each thing. |
| 204      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 205      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 206      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 207      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 208      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 209      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 210      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 211      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 217      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `things` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK079
$ ../engine/build.sh things
Built: things
$ gdb -q ./things
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562d02 in main ()
(gdb) x/i $rip
=> 0x555555562d02 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 79 things
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 157, line 191: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562d02 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe868     140737488349288        r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x7fffffffe858     140737488349272        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d06     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held `0x7fffffffe728`. The processor calculates 0x7fffffffe728 − 8 = 0x7fffffffe720 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe728` and is now `0x7fffffffe720`. `rip` was `0x555555562d02` and is now `0x555555562d06`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 157, line 192: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562d06 <main+4>:    lea    rdi,[rip+0x17f303]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe868     140737488349288        r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x7fffffffe858     140737488349272        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d0d     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562d06` and is now `0x555555562d0d`. The instruction is 7 bytes long (`48 8d 3d 03 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 157, line 193: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562d0d <main+11>:    call   0x555555564f30 <Open_Screen>
(gdb) nexti
[New LWP 99959]
[New LWP 99960]
[New LWP 99961]
[New LWP 99962]
[New LWP 99963]
[New LWP 99964]
[New LWP 99965]
[New LWP 99966]
[New LWP 99968]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe858     140737488349272        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d12     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe868` and is now `0x71c18690`. `rsi` was `0x7fffffffe858` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562d0d` and is now `0x555555562d12`. The instruction is 5 bytes long (`e8 1e 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 157, line 194: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562d12 <main+16>:    lea    rdi,[rip+0x17f2fb]        # 0x5555556e2014
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2014     93824993861652         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d19     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2014` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2014`. `rip` was `0x555555562d12` and is now `0x555555562d19`. The instruction is 7 bytes long (`48 8d 3d fb f2 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 157, line 195: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562d19 <main+23>:    call   0x5555555661b9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x12c18e14421443a3 1351517580846973859    cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe858     140737488349272        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d1e     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x46, 0xffff, 0x0, 0x15, 0x46, 0xffff, 0x0, 0x1c}, v8_half = {0x46, 0xffff, 0x0, 0x15, 0x46, 0xffff, 0x0, 0x1c}, v4_float = {0xffff0046, 0x150000, 0xffff0046, 0x1c0000}, v2_double = {0x150000ffff0046, 0x1c0000ffff0046}, v16_int8 = {0x46, 0x0, 0xff, 0xff, 0x0, 0x0, 0x15, 0x0, 0x46, 0x0, 0xff, 0xff, 0x0, 0x0, 0x1c, 0x0}, v8_int16 = {0x46, 0xffff, 0x0, 0x15, 0x46, 0xffff, 0x0, 0x1c}, v4_int32 = {0xffff0046, 0x150000, 0xffff0046, 0x1c0000}, v2_int64 = {0x150000ffff0046, 0x1c0000ffff0046}, uint128 = 0x1c0000ffff004600150000ffff0046}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xffff, 0x0, 0xb, 0x48, 0xffff, 0x0, 0x48, 0xffff}, v8_half = {0xffff, 0x0, 0xb, 0x48, 0xffff, 0x0, 0x48, 0xffff}, v4_float = {0xffff, 0x48000b, 0xffff, 0xffff0048}, v2_double = {0x48000b0000ffff, 0xffff00480000ffff}, v16_int8 = {0xff, 0xff, 0x0, 0x0, 0xb, 0x0, 0x48, 0x0, 0xff, 0xff, 0x0, 0x0, 0x48, 0x0, 0xff, 0xff}, v8_int16 = {0xffff, 0x0, 0xb, 0x48, 0xffff, 0x0, 0x48, 0xffff}, v4_int32 = {0xffff, 0x48000b, 0xffff, 0xffff0048}, v2_int64 = {0x48000b0000ffff, 0xffff00480000ffff}, uint128 = 0xffff00480000ffff0048000b0000ffff}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x1c, 0x4a, 0xffff, 0xc, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1c, 0x4a, 0xffff, 0xc, 0x0, 0x0, 0x0}, v4_float = {0x1c0000, 0xffff004a, 0xc, 0x0}, v2_double = {0xffff004a001c0000, 0xc}, v16_int8 = {0x0, 0x0, 0x1c, 0x0, 0x4a, 0x0, 0xff, 0xff, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1c, 0x4a, 0xffff, 0xc, 0x0, 0x0, 0x0}, v4_int32 = {0x1c0000, 0xffff004a, 0xc, 0x0}, v2_int64 = {0xffff004a001c0000, 0xc}, uint128 = 0xcffff004a001c0000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x4854, 0x4e49, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v8_half = {0x4854, 0x4e49, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v4_float = {0x4e494854, 0x5347, 0xde, 0x41a}, v2_double = {0x53474e494854, 0x41a000000de}, v16_int8 = {0x54, 0x48, 0x49, 0x4e, 0x47, 0x53, 0x0, 0x0, 0xde, 0x0, 0x0, 0x0, 0x1a, 0x4, 0x0, 0x0}, v8_int16 = {0x4854, 0x4e49, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v4_int32 = {0x4e494854, 0x5347, 0xde, 0x41a}, v2_int64 = {0x53474e494854, 0x41a000000de}, uint128 = 0x41a000000de000053474e494854}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v8_half = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_float = {0x1ab6, 0x20, 0x454a4552, 0x5443}, v2_double = {0x2000001ab6, 0x5443454a4552}, v16_int8 = {0xb6, 0x1a, 0x0, 0x0, 0x20, 0x0, 0x0, 0x0, 0x52, 0x45, 0x4a, 0x45, 0x43, 0x54, 0x0, 0x0}, v8_int16 = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_int32 = {0x1ab6, 0x20, 0x454a4552, 0x5443}, v2_int64 = {0x2000001ab6, 0x5443454a4552}, uint128 = 0x5443454a45520000002000001ab6}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x157a, 0x0, 0x39c, 0x0, 0x4f4e, 0x4544, 0x53, 0x0}, v8_half = {0x157a, 0x0, 0x39c, 0x0, 0x4f4e, 0x4544, 0x53, 0x0}, v4_float = {0x157a, 0x39c, 0x45444f4e, 0x53}, v2_double = {0x39c0000157a, 0x5345444f4e}, v16_int8 = {0x7a, 0x15, 0x0, 0x0, 0x9c, 0x3, 0x0, 0x0, 0x4e, 0x4f, 0x44, 0x45, 0x53, 0x0, 0x0, 0x0}, v8_int16 = {0x157a, 0x0, 0x39c, 0x0, 0x4f4e, 0x4544, 0x53, 0x0}, v4_int32 = {0x157a, 0x39c, 0x45444f4e, 0x53}, v2_int64 = {0x39c0000157a, 0x5345444f4e}, uint128 = 0x5345444f4e0000039c0000157a}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xf76, 0x0, 0x57c, 0x0, 0x4553, 0x5347, 0x0, 0x0}, v8_half = {0xf76, 0x0, 0x57c, 0x0, 0x4553, 0x5347, 0x0, 0x0}, v4_float = {0xf76, 0x57c, 0x53474553, 0x0}, v2_double = {0x57c00000f76, 0x53474553}, v16_int8 = {0x76, 0xf, 0x0, 0x0, 0x7c, 0x5, 0x0, 0x0, 0x53, 0x45, 0x47, 0x53, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf76, 0x0, 0x57c, 0x0, 0x4553, 0x5347, 0x0, 0x0}, v4_int32 = {0xf76, 0x57c, 0x53474553, 0x0}, v2_int64 = {0x57c00000f76, 0x53474553}, uint128 = 0x534745530000057c00000f76}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x4f8, 0x0, 0x942, 0x0, 0x4953, 0x4544, 0x4544, 0x5346}, v8_half = {0x4f8, 0x0, 0x942, 0x0, 0x4953, 0x4544, 0x4544, 0x5346}, v4_float = {0x4f8, 0x942, 0x45444953, 0x53464544}, v2_double = {0x942000004f8, 0x5346454445444953}, v16_int8 = {0xf8, 0x4, 0x0, 0x0, 0x42, 0x9, 0x0, 0x0, 0x53, 0x49, 0x44, 0x45, 0x44, 0x45, 0x46, 0x53}, v8_int16 = {0x4f8, 0x0, 0x942, 0x0, 0x4953, 0x4544, 0x4544, 0x5346}, v4_int32 = {0x4f8, 0x942, 0x45444953, 0x53464544}, v2_int64 = {0x942000004f8, 0x5346454445444953}, uint128 = 0x534645444544495300000942000004f8}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2014` and is now `0x55555796b8f8`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x12c18e14421443a3`. `r10` was `0x0` and is now `0x5000000000000000`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562d19` and is now `0x555555562d1e`. The instruction is 5 bytes long (`e8 9b 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 157, line 196: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562d1e <main+28>:    lea    rdi,[rip+0x17f300]        # 0x5555556e2025
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x12c18e14421443a3 1351517580846973859    cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2025     93824993861669         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d25     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2025` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x55555796b8f8` and is now `0x5555556e2025`. `rip` was `0x555555562d1e` and is now `0x555555562d25`. The instruction is 7 bytes long (`48 8d 3d 00 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 157, line 197: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562d25 <main+35>:    call   0x55555556473b <Load_Map>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562d2a
(gdb) continue
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe858     140737488349272        es     0x0                0
* rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d2a     <main.main_Next>    gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a5d0`. `rdi` was `0x5555556e2025` and is now `0x555557969b34`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0x12c18e14421443a3` and is now `0x7ffff7c12ac8`. `r10` was `0x5000000000000000` and is now `0xa`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562d25` and is now `0x555555562d2a`. The instruction is 5 bytes long (`e8 11 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 157, line 199: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562d2a <main.main_Next>:    call   0x555555564f55 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe540     140737488348480        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe858     140737488349272        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d2f     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe5a0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe5a0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe5a0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe5a0, 0x7ffff4dbe82f}, v16_int8 = {0xa0, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe5a0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe5a0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe5a0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe5a0}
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
- **Registers:**  `rcx` was `0x55555592f0d0` and is now `0x2`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a5d0` and is now `0x1`. `rdi` was `0x555557969b34` and is now `0x7fffebd4d3ac`. `r8` was `0x502010` and is now `0x1`. `r9` was `0x7ffff7c12ac8` and is now `0x1`. `r10` was `0xa` and is now `0x7fffffffe540`. `r11` was `0x7ffff7c12ac0` and is now `0x1`. `rip` was `0x555555562d2a` and is now `0x555555562d2f`. The instruction is 5 bytes long (`e8 26 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 157, line 200: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562d2f <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d31     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562d2f` and is now `0x555555562d31`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 157, line 201: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562d31 <main.main_Next+7>:    je     0x555555562d44 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555562d33     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
0x7fffffffe750:    0x00007fffffffe780    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562d31` and is now `0x555555562d33`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 157, line 202: `call Draw_All_Lines`

*draw all lines*

```text
(gdb) x/i $rip
=> 0x555555562d33 <main.main_Next+9>:    call   0x555555562c57 <Draw_All_Lines.Draw_All_Lines_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe718     0x7fffffffe718       * rip    0x555555562c57     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe718:    0x0000555555562d38    0x0000000000000000
0x7fffffffe728:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe738:    0x00007fffffffe858    0x00000001ffffe868
0x7fffffffe748:    0x0000555555562d02    0x00007fffffffe780
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562d38`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_All_Lines`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe720` and is now `0x7fffffffe718`. `rip` was `0x555555562d33` and is now `0x555555562c57`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe718`, holds `38 2d 56 55 55 55 00 00`. As a number that is `0x555555562d38`.

#### Step 12 of 157, line 121: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562c57 <Draw_All_Lines.Draw_All_Lines_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe710     0x7fffffffe710       * rip    0x555555562c58     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
0x7fffffffe740:    0x00000001ffffe868    0x0000555555562d02
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe718` becomes `0x7fffffffe710`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe718` and is now `0x7fffffffe710`. `rip` was `0x555555562c57` and is now `0x555555562c58`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe710`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 13 of 157, line 122: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562c58 <Draw_All_Lines.Draw_All_Lines_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe708     0x7fffffffe708       * rip    0x555555562c5a     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
0x7fffffffe718:    0x0000555555562d38    0x0000000000000000
0x7fffffffe728:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe738:    0x00007fffffffe858    0x00000001ffffe868
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe710` becomes `0x7fffffffe708`. Then the number `0x7fffffffe858` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe710` and is now `0x7fffffffe708`. `rip` was `0x555555562c58` and is now `0x555555562c5a`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe708`, holds `58 e8 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe858`.

#### Step 14 of 157, line 123: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562c5a <Draw_All_Lines.Draw_All_Lines_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c5e     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held `0x7fffffffe708`. The processor calculates 0x7fffffffe708 − 8 = 0x7fffffffe700 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe708` and is now `0x7fffffffe700`. `rip` was `0x555555562c5a` and is now `0x555555562c5e`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 157, line 124: `mov rbx, [Line_List+List.items]`

*begin with the first line*

```text
(gdb) x/i $rip
=> 0x555555562c5e <Draw_All_Lines.Draw_All_Lines_Push_Registers+7>:    mov    rbx,QWORD PTR [rip+0x1826b3]        # 0x5555556e5318
(gdb) x/8xb 0x5555556e5318
0x5555556e5318:    0x40    0x87    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe858     140737488349272        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c65     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/8xb 0x5555556e5318
0x5555556e5318:    0x40    0x87    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5318`. It copies 8 bytes from the memory at `[Line_List+List.items]` into `rbx`. The number is `0x555557978740`. Before, `rbx` held `0`. That old number is gone now. The memory at `[Line_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555557978740`. `rip` was `0x555555562c5e` and is now `0x555555562c65`. The instruction is 7 bytes long (`48 8b 1d b3 26 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5318`: `40 87 97 57 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555557978740`.

#### Step 16 of 157, line 125: `mov r12d, [Line_List+List.count]`

*load the number of lines*

```text
(gdb) x/i $rip
=> 0x555555562c65 <Draw_All_Lines.Draw_All_Lines_Push_Registers+14>:    mov    r12d,DWORD PTR [rip+0x1826b4]        # 0x5555556e5320
(gdb) x/4xb 0x5555556e5320
0x5555556e5320:    0x4b    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c6c     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/4xb 0x5555556e5320
0x5555556e5320:    0x4b    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5320`. It copies 4 bytes from the memory at `[Line_List+List.count]` into `r12d`. The number is 75 (in hex `0x4b`). Before, `r12d` held `0xffffe858` (with a sign that is -6056). That old number is gone now. The memory at `[Line_List+List.count]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe858` and is now `0x4b`. `rip` was `0x555555562c65` and is now `0x555555562c6c`. The instruction is 7 bytes long (`44 8b 25 b4 26 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5320`: `4b 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 75 (in hex `0x4b`).

#### Step 17 of 157, line 127: `mov rdi, rbx`

*load the line*

```text
(gdb) x/i $rip
=> 0x555555562c6c <Draw_All_Lines.Draw_All_Lines_Next>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c6f     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555557978740`. Before, `rdi` held `0x7fffebd4d3ac`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x555557978740`. `rip` was `0x555555562c6c` and is now `0x555555562c6f`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 157, line 128: `call Draw_Flat_Line`

*draw it*

```text
(gdb) x/i $rip
=> 0x555555562c6f <Draw_All_Lines.Draw_All_Lines_Next+3>:    call   0x555555562bfe <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6f8     0x7fffffffe6f8       * rip    0x555555562bfe     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
0x7fffffffe718:    0x0000555555562d38    0x0000000000000000
0x7fffffffe728:    0x00007ffff7a2a601    0x0000000000000001
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c74`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Flat_Line`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe700` and is now `0x7fffffffe6f8`. `rip` was `0x555555562c6f` and is now `0x555555562bfe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6f8`, holds `74 2c 56 55 55 55 00 00`. As a number that is `0x555555562c74`.

#### Step 19 of 157, line 83: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bfe <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6f0     0x7fffffffe6f0       * rip    0x555555562bff     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe6f8` becomes `0x7fffffffe6f0`. Then the number `0x555557978740` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe6f8` and is now `0x7fffffffe6f0`. `rip` was `0x555555562bfe` and is now `0x555555562bff`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6f0`, holds `40 87 97 57 55 55 00 00`. As a number that is `0x555557978740`.

#### Step 20 of 157, line 84: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bff <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e8     0x7fffffffe6e8       * rip    0x555555562c01     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
0x7fffffffe718:    0x0000555555562d38    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe6f0` becomes `0x7fffffffe6e8`. Then the number 75 (in hex `0x4b`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe6f0` and is now `0x7fffffffe6e8`. `rip` was `0x555555562bff` and is now `0x555555562c01`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6e8`, holds `4b 00 00 00 00 00 00 00`. As a number that is 75 (in hex `0x4b`).

#### Step 21 of 157, line 85: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562c01 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c03     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe6e8` becomes `0x7fffffffe6e0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe6e8` and is now `0x7fffffffe6e0`. `rip` was `0x555555562c01` and is now `0x555555562c03`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6e0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 22 of 157, line 86: `mov rbx, rdi`

*keep the line*

```text
(gdb) x/i $rip
=> 0x555555562c03 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c06     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555557978740`. The same number was already there, so nothing looks different, but the copy did happen. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c06`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 157, line 87: `movss xmm0, [rbx+Line.x1]`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x555557978740
0x555557978740:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c0a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/4xb 0x555557978740
0x555557978740:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978740`. That is the address: `0x555557978740`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x1]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c06` and is now `0x555555562c0a`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978740`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 24 of 157, line 88: `movss xmm1, [rbx+Line.y1]`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x555555562c0a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+12>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555557978744
0x555557978744:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c0f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/4xb 0x555557978744
0x555557978744:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978740`. It calculates `rbx+0x4` and gets `0x555557978744`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y1]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c0a` and is now `0x555555562c0f`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978744`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 25 of 157, line 89: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562c0f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+17>:    call   0x555555562bd0 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bd0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c14`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe6e0` and is now `0x7fffffffe6d8`. `rip` was `0x555555562c0f` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6d8`, holds `14 2c 56 55 55 55 00 00`. As a number that is `0x555555562c14`.

#### Step 26 of 157, line 64: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x17f45b]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bd8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd0` and is now `0x555555562bd8`. The instruction is 8 bytes long (`f3 0f 59 05 5b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 27 of 157, line 65: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x17f44b]        # 0x5555556e202b
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562be0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 0 + 40 = 40. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 58 05 4b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 28 of 157, line 66: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562be0 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
* rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562be4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** It makes a whole number from the float 40. It rounds to the nearest whole number, and `eax` becomes 40.
- **Registers:**  `rax` was `0x1` and is now `0x28`. `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 157, line 67: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562be4 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x17f447]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bec     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562bec`. The instruction is 8 bytes long (`f3 0f 59 0d 47 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 30 of 157, line 68: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e202f
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bf4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf4`. The instruction is 8 bytes long (`f3 0f 10 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 31 of 157, line 69: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x7fffffffe540     140737488348480        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bf8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 380 − 0 = 380. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 157, line 70: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472       * r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bfd     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** It makes a whole number from the float 380. It rounds to the nearest whole number, and `r10d` becomes 380.
- **Registers:**  `r10` was `0x7fffffffe540` and is now `0x17c`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 157, line 71: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c14     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c14`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe6d8` and is now `0x7fffffffe6e0`. `rip` was `0x555555562bfd` and is now `0x555555562c14`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe6d8`. There stood `14 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 157, line 90: `mov r12d, eax`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562c14 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+22>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c17     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 40 (in hex `0x28`). Before, `r12d` held 75 (in hex `0x4b`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x4b` and is now `0x28`. `rip` was `0x555555562c14` and is now `0x555555562c17`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 157, line 91: `mov r13d, r10d`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562c17 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+25>:    mov    r13d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                    * r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c1a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r13d`. The number is 380 (in hex `0x17c`). Before, `r13d` held `1`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x17c`. `rip` was `0x555555562c17` and is now `0x555555562c1a`. The instruction is 3 bytes long (`45 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 157, line 92: `movss xmm0, [rbx+Line.x2]`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x555555562c1a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+28>:    movss  xmm0,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555557978748
0x555557978748:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c1f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/4xb 0x555557978748
0x555557978748:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978740`. It calculates `rbx+0x8` and gets `0x555557978748`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x2]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c1f`. The instruction is 5 bytes long (`f3 0f 10 43 08`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978748`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 37 of 157, line 93: `movss xmm1, [rbx+Line.y2]`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x555555562c1f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+33>:    movss  xmm1,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x55555797874c
0x55555797874c:    0x00    0x00    0xc0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c24     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/4xb 0x55555797874c
0x55555797874c:    0x00    0x00    0xc0    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c00000, 0x0, 0x0, 0x0}, v2_double = {0x43c00000, 0x0}, v16_int8 = {0x0, 0x0, 0xc0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c00000, 0x0}, uint128 = 0x43c00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978740`. It calculates `rbx+0xc` and gets `0x55555797874c`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y2]` into `xmm1`. The number is 384. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1f` and is now `0x555555562c24`. The instruction is 5 bytes long (`f3 0f 10 4b 0c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555797874c`: `00 00 c0 43`. The lowest byte stands first. Reading does not change them. As a float that is 384.

#### Step 38 of 157, line 94: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562c24 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+38>:    call   0x555555562bd0 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bd0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c29`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe6e0` and is now `0x7fffffffe6d8`. `rip` was `0x555555562c24` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6d8`, holds `29 2c 56 55 55 55 00 00`. As a number that is `0x555555562c29`.

#### Step 39 of 157, line 64: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x17f45b]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bd8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd0` and is now `0x555555562bd8`. The instruction is 8 bytes long (`f3 0f 59 05 5b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 40 of 157, line 65: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x17f44b]        # 0x5555556e202b
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562be0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 0 + 40 = 40. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 58 05 4b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 41 of 157, line 66: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562be0 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562be4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** It makes a whole number from the float 40. It rounds to the nearest whole number, and `eax` becomes 40.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 157, line 67: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562be4 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x17f447]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bec     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43066666, 0x0, 0x0, 0x0}, v2_double = {0x43066666, 0x0}, v16_int8 = {0x66, 0x66, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43066666, 0x0, 0x0, 0x0}, v2_int64 = {0x43066666, 0x0}, uint128 = 0x43066666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 384 × 0.35 = 134.4. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562bec`. The instruction is 8 bytes long (`f3 0f 59 0d 47 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 43 of 157, line 68: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e202f
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bf4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf4`. The instruction is 8 bytes long (`f3 0f 10 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 44 of 157, line 69: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bf8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4375999a, 0x0, 0x0, 0x0}, v2_double = {0x4375999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x75, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4375999a, 0x0, 0x0, 0x0}, v2_int64 = {0x4375999a, 0x0}, uint128 = 0x4375999a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43066666, 0x0, 0x0, 0x0}, v2_double = {0x43066666, 0x0}, v16_int8 = {0x66, 0x66, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43066666, 0x0, 0x0, 0x0}, v2_int64 = {0x43066666, 0x0}, uint128 = 0x43066666}
```

- **What:** It calculates with the lowest float of each register: 380 − 134.4 = 245.6. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 157, line 70: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472       * r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bfd     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4375999a, 0x0, 0x0, 0x0}, v2_double = {0x4375999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x75, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4375999a, 0x0, 0x0, 0x0}, v2_int64 = {0x4375999a, 0x0}, uint128 = 0x4375999a}
```

- **What:** It makes a whole number from the float 245.6. It rounds to the nearest whole number, and `r10d` becomes 246.
- **Registers:**  `r10` was `0x17c` and is now `0xf6`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 157, line 71: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c29     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c29`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe6d8` and is now `0x7fffffffe6e0`. `rip` was `0x555555562bfd` and is now `0x555555562c29`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe6d8`. There stood `29 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 157, line 95: `mov r11d, GREEN`

*expect a wall*

```text
(gdb) x/i $rip
=> 0x555555562c29 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+43>:    mov    r11d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                    * r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c2f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff88ff39` into `r11d`. That fills 4 bytes. Before, `r11d` held `1`. That old number is gone now. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562c29` and is now `0x555555562c2f`. The instruction is 6 bytes long (`41 bb 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 157, line 96: `mov r9d, GRAY`

*color of an open line*

```text
(gdb) x/i $rip
=> 0x555555562c2f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+49>:    mov    r9d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x28               40                   * r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c35     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff5a5446` into `r9d`. That fills 4 bytes. Before, `r9d` held `1`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x1` and is now `0xff5a5446`. `rip` was `0x555555562c2f` and is now `0x555555562c35`. The instruction is 6 bytes long (`41 b9 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 157, line 97: `cmp qword [rbx+Line.back], 0`

*is there a room behind it?*

```text
(gdb) x/i $rip
=> 0x555555562c35 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+55>:    cmp    QWORD PTR [rbx+0x28],0x0
(gdb) x/8xb 0x555557978768
0x555557978768:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c3a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/8xb 0x555557978768
0x555557978768:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978740`. It calculates `rbx+0x28` and gets `0x555557978768`. `cmp` compares the memory at `[rbx+Line.back]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`48 83 7b 28 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978768`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 50 of 157, line 98: `cmovne r11d, r9d`

*if so, one can look through*

```text
(gdb) x/i $rip
=> 0x555555562c3a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+60>:    cmovne r11d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x555557978740     93825030129472         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c3e     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is no, so it copies nothing and `r11d` keeps `0xff88ff39` (with a sign that is -7798983).
- **Registers:**  `rip` was `0x555555562c3a` and is now `0x555555562c3e`. The instruction is 4 bytes long (`45 0f 45 d9`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 157, line 99: `mov edi, r12d`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x555555562c3e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+64>:    mov    edi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
* rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c41     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r12d` into `edi`. The number is 40 (in hex `0x28`). Before, `edi` held `0x57978740`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555557978740` and is now `0x28`. `rip` was `0x555555562c3e` and is now `0x555555562c41`. The instruction is 3 bytes long (`44 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 157, line 100: `mov esi, r13d`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x555555562c41 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+67>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
* rsi 0x17c              380                    r13 0x17c              380                    fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c44     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is 380 (in hex `0x17c`). Before, `esi` held `1`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0x17c`. `rip` was `0x555555562c41` and is now `0x555555562c44`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 157, line 101: `mov edx, eax`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x555555562c44 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+70>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
* rdx 0x28               40                     r12 0x28               40                     es     0x0                0
  rsi 0x17c              380                    r13 0x17c              380                    fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c46     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 40 (in hex `0x28`). Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x28`. `rip` was `0x555555562c44` and is now `0x555555562c46`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 157, line 102: `mov ecx, r10d`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x555555562c46 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+72>:    mov    ecx,r10d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
* rcx 0xf6               246                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x28               40                     r12 0x28               40                     es     0x0                0
  rsi 0x17c              380                    r13 0x17c              380                    fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c49     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `ecx`. The number is 246 (in hex `0xf6`). Before, `ecx` held `2`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0xf6`. `rip` was `0x555555562c46` and is now `0x555555562c49`. The instruction is 3 bytes long (`44 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 157, line 103: `mov r8d, r11d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c49 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+75>:    mov    r8d,r11d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0xf6               246                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x28               40                     r12 0x28               40                     es     0x0                0
  rsi 0x17c              380                    r13 0x17c              380                    fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c4c     <Draw_Flat_Line.Dra…   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r11d` into `r8d`. The number is `0xff88ff39` (with a sign that is -7798983). Before, `r8d` held `1`. That old number is gone now. `r11d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562c49` and is now `0x555555562c4c`. The instruction is 3 bytes long (`45 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 157, line 104: `call DrawLine wrt ..plt`

*draw the line*

```text
(gdb) x/i $rip
=> 0x555555562c4c <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+78>:    call   0x555555619ae0 <DrawLine>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c51
(gdb) continue
(gdb) info registers
* rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
* rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
* rdx 0x555555905e88     93824996105864         r12 0x28               40                     es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x17c              380                    fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c51     <Draw_Flat_Line.Dra…   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004b
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43760000, 0x0, 0x0, 0x0}, v2_double = {0x43760000, 0x0}, v16_int8 = {0x0, 0x0, 0x76, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43760000, 0x0, 0x0, 0x0}, v2_int64 = {0x43760000, 0x0}, uint128 = 0x43760000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
```

- **What:** It calls a function that we did not write: `DrawLine wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x28` and is now `0x555555905e88`. `rcx` was `0xf6` and is now `0xff`. `rdx` was `0x28` and is now `0x555555905e88`. `rsi` was `0x17c` and is now `0x555558043450`. `rdi` was `0x28` and is now `0x555558043450`. `r8` was `0xff88ff39` and is now `0x5555580a4d10`. `rip` was `0x555555562c4c` and is now `0x555555562c51`. The instruction is 5 bytes long (`e8 8f 6e 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 157, line 106: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c51 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x28               40                     es     0x0                0
  rsi 0x555558043450     93825037251664       * r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e8     0x7fffffffe6e8       * rip    0x555555562c53     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e8:    0x000000000000004b    0x0000555557978740
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
0x7fffffffe718:    0x0000555555562d38    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe6e0` becomes `0x7fffffffe6e8`.
- **Registers:**  `rsp` was `0x7fffffffe6e0` and is now `0x7fffffffe6e8`. `r13` was `0x17c` and is now `0x1`. `rip` was `0x555555562c51` and is now `0x555555562c53`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe6e0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 58 of 157, line 107: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c53 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+2>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x4b               75                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6f0     0x7fffffffe6f0       * rip    0x555555562c55     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6f0:    0x0000555557978740    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: 75 (in hex `0x4b`). Then `rsp` becomes 8 larger: `0x7fffffffe6e8` becomes `0x7fffffffe6f0`.
- **Registers:**  `rsp` was `0x7fffffffe6e8` and is now `0x7fffffffe6f0`. `r12` was `0x28` and is now `0x4b`. `rip` was `0x555555562c53` and is now `0x555555562c55`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe6e8`. There stood `4b 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 157, line 108: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c55 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4b               75                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6f8     0x7fffffffe6f8       * rip    0x555555562c56     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
0x7fffffffe718:    0x0000555555562d38    0x0000000000000000
0x7fffffffe728:    0x00007ffff7a2a601    0x0000000000000001
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x555557978740`. Then `rsp` becomes 8 larger: `0x7fffffffe6f0` becomes `0x7fffffffe6f8`.
- **Registers:**  `rsp` was `0x7fffffffe6f0` and is now `0x7fffffffe6f8`. `rip` was `0x555555562c55` and is now `0x555555562c56`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe6f0`. There stood `40 87 97 57 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 157, line 109: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562c56 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978740     93825030129472         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4b               75                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c74     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c74`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe6f8` and is now `0x7fffffffe700`. `rip` was `0x555555562c56` and is now `0x555555562c74`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe6f8`. There stood `74 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 157, line 129: `add rbx, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x555555562c74 <Draw_All_Lines.Draw_All_Lines_Next+8>:    add    rbx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
* rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4b               75                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c78     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rbx` held `0x555557978740`. The processor calculates 0x555557978740 + 48 = 0x555557978770 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555557978740` and is now `0x555557978770`. `rip` was `0x555555562c74` and is now `0x555555562c78`. The instruction is 4 bytes long (`48 83 c3 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 157, line 130: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c78 <Draw_All_Lines.Draw_All_Lines_Next+12>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c7b     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `r12d` held 75 (in hex `0x4b`). `dec` subtracts 1, and now it holds 74 (in hex `0x4a`).
- **Registers:**  `r12` was `0x4b` and is now `0x4a`. `rip` was `0x555555562c78` and is now `0x555555562c7b`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 157, line 131: `jnz .Draw_All_Lines_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7b <Draw_All_Lines.Draw_All_Lines_Next+15>:    jne    0x555555562c6c <Draw_All_Lines.Draw_All_Lines_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c6c     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_All_Lines_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562c6c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 157, line 127: `mov rdi, rbx`

*load the line*

```text
(gdb) x/i $rip
=> 0x555555562c6c <Draw_All_Lines.Draw_All_Lines_Next>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe700     0x7fffffffe700       * rip    0x555555562c6f     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe730:    0x0000000000000001    0x00007fffffffe858
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555557978770`. Before, `rdi` held `0x555558043450`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555558043450` and is now `0x555557978770`. `rip` was `0x555555562c6c` and is now `0x555555562c6f`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 157, line 128: `call Draw_Flat_Line`

*draw it*

```text
(gdb) x/i $rip
=> 0x555555562c6f <Draw_All_Lines.Draw_All_Lines_Next+3>:    call   0x555555562bfe <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6f8     0x7fffffffe6f8       * rip    0x555555562bfe     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
0x7fffffffe718:    0x0000555555562d38    0x0000000000000000
0x7fffffffe728:    0x00007ffff7a2a601    0x0000000000000001
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c74`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Flat_Line`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe700` and is now `0x7fffffffe6f8`. `rip` was `0x555555562c6f` and is now `0x555555562bfe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6f8`, holds `74 2c 56 55 55 55 00 00`. As a number that is `0x555555562c74`.

#### Step 66 of 157, line 83: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bfe <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6f0     0x7fffffffe6f0       * rip    0x555555562bff     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
0x7fffffffe720:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe6f8` becomes `0x7fffffffe6f0`. Then the number `0x555557978770` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe6f8` and is now `0x7fffffffe6f0`. `rip` was `0x555555562bfe` and is now `0x555555562bff`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6f0`, holds `70 87 97 57 55 55 00 00`. As a number that is `0x555557978770`.

#### Step 67 of 157, line 84: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bff <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e8     0x7fffffffe6e8       * rip    0x555555562c01     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
0x7fffffffe718:    0x0000555555562d38    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe6f0` becomes `0x7fffffffe6e8`. Then the number 74 (in hex `0x4a`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe6f0` and is now `0x7fffffffe6e8`. `rip` was `0x555555562bff` and is now `0x555555562c01`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6e8`, holds `4a 00 00 00 00 00 00 00`. As a number that is 74 (in hex `0x4a`).

#### Step 68 of 157, line 85: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562c01 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c03     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe6e8` becomes `0x7fffffffe6e0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe6e8` and is now `0x7fffffffe6e0`. `rip` was `0x555555562c01` and is now `0x555555562c03`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6e0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 69 of 157, line 86: `mov rbx, rdi`

*keep the line*

```text
(gdb) x/i $rip
=> 0x555555562c03 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c06     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555557978770`. The same number was already there, so nothing looks different, but the copy did happen. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c06`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 157, line 87: `movss xmm0, [rbx+Line.x1]`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x555557978770
0x555557978770:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c0a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/4xb 0x555557978770
0x555557978770:    0x00    0x00    0x40    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978770`. That is the address: `0x555557978770`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x1]` into `xmm0`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c06` and is now `0x555555562c0a`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978770`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 71 of 157, line 88: `movss xmm1, [rbx+Line.y1]`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x555555562c0a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+12>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555557978774
0x555557978774:    0x00    0x00    0x00    0x43
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c0f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/4xb 0x555557978774
0x555557978774:    0x00    0x00    0x00    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978770`. It calculates `rbx+0x4` and gets `0x555557978774`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y1]` into `xmm1`. The number is 128. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c0a` and is now `0x555555562c0f`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978774`: `00 00 00 43`. The lowest byte stands first. Reading does not change them. As a float that is 128.

#### Step 72 of 157, line 89: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562c0f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+17>:    call   0x555555562bd0 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bd0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c14`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe6e0` and is now `0x7fffffffe6d8`. `rip` was `0x555555562c0f` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6d8`, holds `14 2c 56 55 55 55 00 00`. As a number that is `0x555555562c14`.

#### Step 73 of 157, line 64: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x17f45b]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bd8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42866666, 0x0, 0x0, 0x0}, v2_double = {0x42866666, 0x0}, v16_int8 = {0x66, 0x66, 0x86, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42866666, 0x0, 0x0, 0x0}, v2_int64 = {0x42866666, 0x0}, uint128 = 0x42866666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 192 × 0.35 = 67.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd0` and is now `0x555555562bd8`. The instruction is 8 bytes long (`f3 0f 59 05 5b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 74 of 157, line 65: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x17f44b]        # 0x5555556e202b
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562be0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 67.2 + 40 = 107.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 58 05 4b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 75 of 157, line 66: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562be0 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
* rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562be4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** It makes a whole number from the float 107.2. It rounds to the nearest whole number, and `eax` becomes 107.
- **Registers:**  `rax` was `0x555555905e88` and is now `0x6b`. `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 157, line 67: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562be4 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x17f447]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bec     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42333333, 0x0, 0x0, 0x0}, v2_double = {0x42333333, 0x0}, v16_int8 = {0x33, 0x33, 0x33, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42333333, 0x0, 0x0, 0x0}, v2_int64 = {0x42333333, 0x0}, uint128 = 0x42333333}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 128 × 0.35 = 44.8. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562bec`. The instruction is 8 bytes long (`f3 0f 59 0d 47 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 77 of 157, line 68: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e202f
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bf4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf4`. The instruction is 8 bytes long (`f3 0f 10 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 78 of 157, line 69: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bf8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a7999a, 0x0, 0x0, 0x0}, v2_double = {0x43a7999a, 0x0}, v16_int8 = {0x9a, 0x99, 0xa7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a7999a, 0x0, 0x0, 0x0}, v2_int64 = {0x43a7999a, 0x0}, uint128 = 0x43a7999a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42333333, 0x0, 0x0, 0x0}, v2_double = {0x42333333, 0x0}, v16_int8 = {0x33, 0x33, 0x33, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42333333, 0x0, 0x0, 0x0}, v2_int64 = {0x42333333, 0x0}, uint128 = 0x42333333}
```

- **What:** It calculates with the lowest float of each register: 380 − 44.8 = 335.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 157, line 70: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520       * r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bfd     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c14    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a7999a, 0x0, 0x0, 0x0}, v2_double = {0x43a7999a, 0x0}, v16_int8 = {0x9a, 0x99, 0xa7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a7999a, 0x0, 0x0, 0x0}, v2_int64 = {0x43a7999a, 0x0}, uint128 = 0x43a7999a}
```

- **What:** It makes a whole number from the float 335.2. It rounds to the nearest whole number, and `r10d` becomes 335.
- **Registers:**  `r10` was `0xf6` and is now `0x14f`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 157, line 71: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c14     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c14`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe6d8` and is now `0x7fffffffe6e0`. `rip` was `0x555555562bfd` and is now `0x555555562c14`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe6d8`. There stood `14 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 81 of 157, line 90: `mov r12d, eax`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562c14 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+22>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c17     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 107 (in hex `0x6b`). Before, `r12d` held 74 (in hex `0x4a`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x4a` and is now `0x6b`. `rip` was `0x555555562c14` and is now `0x555555562c17`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 157, line 91: `mov r13d, r10d`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562c17 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+25>:    mov    r13d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664       * r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c1a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r13d`. The number is 335 (in hex `0x14f`). Before, `r13d` held `1`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x14f`. `rip` was `0x555555562c17` and is now `0x555555562c1a`. The instruction is 3 bytes long (`45 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 157, line 92: `movss xmm0, [rbx+Line.x2]`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x555555562c1a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+28>:    movss  xmm0,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555557978778
0x555557978778:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c1f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/4xb 0x555557978778
0x555557978778:    0x00    0x00    0x40    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978770`. It calculates `rbx+0x8` and gets `0x555557978778`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x2]` into `xmm0`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c1f`. The instruction is 5 bytes long (`f3 0f 10 43 08`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978778`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 84 of 157, line 93: `movss xmm1, [rbx+Line.y2]`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x555555562c1f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+33>:    movss  xmm1,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x55555797877c
0x55555797877c:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c24     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/4xb 0x55555797877c
0x55555797877c:    0x00    0x00    0x80    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43800000, 0x0, 0x0, 0x0}, v2_double = {0x43800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43800000, 0x0, 0x0, 0x0}, v2_int64 = {0x43800000, 0x0}, uint128 = 0x43800000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978770`. It calculates `rbx+0xc` and gets `0x55555797877c`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y2]` into `xmm1`. The number is 256. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1f` and is now `0x555555562c24`. The instruction is 5 bytes long (`f3 0f 10 4b 0c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555797877c`: `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 85 of 157, line 94: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562c24 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+38>:    call   0x555555562bd0 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bd0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c29`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe6e0` and is now `0x7fffffffe6d8`. `rip` was `0x555555562c24` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe6d8`, holds `29 2c 56 55 55 55 00 00`. As a number that is `0x555555562c29`.

#### Step 86 of 157, line 64: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x17f45b]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bd8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42866666, 0x0, 0x0, 0x0}, v2_double = {0x42866666, 0x0}, v16_int8 = {0x66, 0x66, 0x86, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42866666, 0x0, 0x0, 0x0}, v2_int64 = {0x42866666, 0x0}, uint128 = 0x42866666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 192 × 0.35 = 67.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd0` and is now `0x555555562bd8`. The instruction is 8 bytes long (`f3 0f 59 05 5b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 87 of 157, line 65: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x17f44b]        # 0x5555556e202b
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562be0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 67.2 + 40 = 107.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 58 05 4b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 88 of 157, line 66: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562be0 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562be4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** It makes a whole number from the float 107.2. It rounds to the nearest whole number, and `eax` becomes 107.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 157, line 67: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562be4 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x17f447]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bec     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b33333, 0x0, 0x0, 0x0}, v2_double = {0x42b33333, 0x0}, v16_int8 = {0x33, 0x33, 0xb3, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b33333, 0x0, 0x0, 0x0}, v2_int64 = {0x42b33333, 0x0}, uint128 = 0x42b33333}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 256 × 0.35 = 89.6. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562bec`. The instruction is 8 bytes long (`f3 0f 59 0d 47 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 90 of 157, line 68: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e202f
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bf4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf4`. The instruction is 8 bytes long (`f3 0f 10 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 91 of 157, line 69: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bf8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43913333, 0x0, 0x0, 0x0}, v2_double = {0x43913333, 0x0}, v16_int8 = {0x33, 0x33, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43913333, 0x0, 0x0, 0x0}, v2_int64 = {0x43913333, 0x0}, uint128 = 0x43913333}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b33333, 0x0, 0x0, 0x0}, v2_double = {0x42b33333, 0x0}, v16_int8 = {0x33, 0x33, 0xb3, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b33333, 0x0, 0x0, 0x0}, v2_int64 = {0x42b33333, 0x0}, uint128 = 0x42b33333}
```

- **What:** It calculates with the lowest float of each register: 380 − 89.6 = 290.4. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 157, line 70: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520       * r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6d8     0x7fffffffe6d8       * rip    0x555555562bfd     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6d8:    0x0000555555562c29    0x0000000000000001
0x7fffffffe6e8:    0x000000000000004a    0x0000555557978770
0x7fffffffe6f8:    0x0000555555562c74    0x00007fffffffe7d0
0x7fffffffe708:    0x00007fffffffe858    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43913333, 0x0, 0x0, 0x0}, v2_double = {0x43913333, 0x0}, v16_int8 = {0x33, 0x33, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43913333, 0x0, 0x0, 0x0}, v2_int64 = {0x43913333, 0x0}, uint128 = 0x43913333}
```

- **What:** It makes a whole number from the float 290.4. It rounds to the nearest whole number, and `r10d` becomes 290.
- **Registers:**  `r10` was `0x14f` and is now `0x122`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 157, line 71: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c29     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c29`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe6d8` and is now `0x7fffffffe6e0`. `rip` was `0x555555562bfd` and is now `0x555555562c29`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe6d8`. There stood `29 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 94 of 157, line 95: `mov r11d, GREEN`

*expect a wall*

```text
(gdb) x/i $rip
=> 0x555555562c29 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+43>:    mov    r11d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c2f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff88ff39` into `r11d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c29` and is now `0x555555562c2f`. The instruction is 6 bytes long (`41 bb 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 157, line 96: `mov r9d, GRAY`

*color of an open line*

```text
(gdb) x/i $rip
=> 0x555555562c2f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+49>:    mov    r9d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c35     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff5a5446` into `r9d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c35`. The instruction is 6 bytes long (`41 b9 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 157, line 97: `cmp qword [rbx+Line.back], 0`

*is there a room behind it?*

```text
(gdb) x/i $rip
=> 0x555555562c35 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+55>:    cmp    QWORD PTR [rbx+0x28],0x0
(gdb) x/8xb 0x555557978798
0x555557978798:    0x50    0x76    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c3a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/8xb 0x555557978798
0x555557978798:    0x50    0x76    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978770`. It calculates `rbx+0x28` and gets `0x555557978798`. `cmp` compares the memory at `[rbx+Line.back]`, which holds `0x555557977650`, with the number `0`. Secretly it subtracts: 0x555557977650 − 0 = 0x555557977650. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`48 83 7b 28 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978798`: `50 76 97 57 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555557977650`.

#### Step 97 of 157, line 98: `cmovne r11d, r9d`

*if so, one can look through*

```text
(gdb) x/i $rip
=> 0x555555562c3a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+60>:    cmovne r11d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978770     93825030129520         r10 0x122              290                    ss     0x2b               43
  rcx 0xff               255                  * r11 0xff5a5446         4284109894             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978770     93825030129520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe7d0     0x7fffffffe7d0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe6e0     0x7fffffffe6e0       * rip    0x555555562c3e     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe6e0:    0x0000000000000001    0x000000000000004a
0x7fffffffe6f0:    0x0000555557978770    0x0000555555562c74
0x7fffffffe700:    0x00007fffffffe7d0    0x00007fffffffe858
0x7fffffffe710:    0x0000000000000000    0x0000555555562d38
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is yes, so it copies `0xff5a5446` (with a sign that is -10857402) from `r9d` into `r11d`.
- **Registers:**  `r11` was `0xff88ff39` and is now `0xff5a5446`. `rip` was `0x555555562c3a` and is now `0x555555562c3e`. The instruction is 4 bytes long (`45 0f 45 d9`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 87 to 123 of the 123 steps of `above`.** You find all of them in the extra book [55-map.pdf](../textbook/steps/55-map.pdf).

**This page shows the steps 1 to 97 of the 157 steps of `things`.** You find all of them in the extra book [55-map.pdf](../textbook/steps/55-map.pdf).

---

## More Programs

The extra book [55-map.pdf](../textbook/steps/55-map.pdf) shows the steps of the other programs of this chapter, too: `actions` (129), `broken` (123), `fixed` (123), `rooms` (254), `walker` (216).

[Back to Week 79](WEEK079.md)
