# Week 60a: Every Line and Every Step in GDB

This is the second notebook of [Week 60](WEEK060.md), *Floating-Point Numbers: xmm Registers, Rounding and Converting*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 59a](../WEEK059/WEEK059a.md) has stopped. There you also find the source code of `convert`, and the way into `gdb`.

#### Step 4 of 11, line 49: `cvttss2si esi, xmm0`

*cut the part behind the point*

```text
(gdb) x/i $rip
=> 0x555555555154 <main+20>:    cvttss2si esi,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555158     <main+24>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40600000, 0x0, 0x0, 0x0}, v2_double = {0x40600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40600000, 0x0, 0x0, 0x0}, v2_int64 = {0x40600000, 0x0}, uint128 = 0x40600000}
```

- **What:** It makes a whole number from the float 3.5. Everything behind the point is cut off, and `esi` becomes 3.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x3`. `rip` was `0x555555555154` and is now `0x555555555158`. The instruction is 4 bytes long (`f3 0f 2c f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 11, line 50: `cvtss2si edx, xmm0`

*round to the nearest number*

```text
(gdb) x/i $rip
=> 0x555555555158 <main+24>:    cvtss2si edx,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x4                4                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main+28>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40600000, 0x0, 0x0, 0x0}, v2_double = {0x40600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40600000, 0x0, 0x0, 0x0}, v2_int64 = {0x40600000, 0x0}, uint128 = 0x40600000}
```

- **What:** It makes a whole number from the float 3.5. It rounds to the nearest whole number, and `edx` becomes 4.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x4`. `rip` was `0x555555555158` and is now `0x55555555515c`. The instruction is 4 bytes long (`f3 0f 2d d0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 11, line 51: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515c <main+28>:    lea    rdi,[rip+0x2eb5]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main+35>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558018`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`48 8d 3d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 11, line 52: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555163 <main+35>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main+37>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555163` and is now `0x555555555165`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 11, line 53: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555165 <main+37>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555516a
(gdb) continue
(gdb) info registers
* rax 0x11               17                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516a     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x7563, 0x2074, 0x2c33, 0x7220, 0x756f, 0x646e, 0x6465, 0x3420}, v8_half = {0x7563, 0x2074, 0x2c33, 0x7220, 0x756f, 0x646e, 0x6465, 0x3420}, v4_float = {0x20747563, 0x72202c33, 0x646e756f, 0x34206465}, v2_double = {0x72202c3320747563, 0x34206465646e756f}, v16_int8 = {0x63, 0x75, 0x74, 0x20, 0x33, 0x2c, 0x20, 0x72, 0x6f, 0x75, 0x6e, 0x64, 0x65, 0x64, 0x20, 0x34}, v8_int16 = {0x7563, 0x2074, 0x2c33, 0x7220, 0x756f, 0x646e, 0x6465, 0x3420}, v4_int32 = {0x20747563, 0x72202c33, 0x646e756f, 0x34206465}, v2_int64 = {0x72202c3320747563, 0x34206465646e756f}, uint128 = 0x34206465646e756f72202c3320747563}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffff00, 0xffffffffffffffff}, v16_int8 = {0x0, 0xff <repeats 15 times>}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffff00, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffff00, 0xffffffffffffffff}, v16_int8 = {0x0, 0xff <repeats 15 times>}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffff00, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 17 (in hex `0x11`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x11`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x3` and is now `0x0`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555165` and is now `0x55555555516a`. The instruction is 5 bytes long (`e8 c6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 11, line 55: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 17 (in hex `0x11`).
- **Registers:**  `rax` was `0x11` and is now `0x0`. `rip` was `0x55555555516a` and is now `0x55555555516c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 11, line 56: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555516c` and is now `0x555555555170`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 11 of 11, line 57: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x7c28353d289e1624
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555170` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `bits.asm`: the source code

```nasm
;
; FILE: bits.asm
;
; DESCRIPTION:
; Cuts three numbers with a point into their parts.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Numbers:
  dd        1.0, -2.5, 0.1                                      ; three numbers with a point
Text:
  db        "%08X  sign %d  exponent %3d  ", 0                  ; first part of a line
Text_Rest:
  db        "fraction %06X", 10, 0                              ; second part of a line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the bits of three floats.
;
; @details 1 bit for the sign, 8 for the exponent, 23 for the fraction.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Numbers]                                      ; load address of the list
  mov       r12d, [rax+rbx*4]                                   ; load the bits, not the number
  mov       esi, r12d                                           ; load all bits
  mov       edx, r12d                                           ; load them again
  shr       edx, 31                                             ; keep only the sign
  mov       ecx, r12d                                           ; load them again
  shr       ecx, 23                                             ; move the exponent to the right
  and       ecx, 0xFF                                           ; keep its 8 bits
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Rest]                                    ; load address of the line
  mov       esi, r12d                                           ; load all bits
  and       esi, 0x7FFFFF                                       ; keep the lowest 23 bits
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Numbers:`                                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 24       | `dd 1.0, -2.5, 0.1`                                       | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 25       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%08X sign %d exponent %3d ", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 27       | `Text_Rest:`                                              | A name for the memory that follows. In the code, `Text_Rest` is the address of its first byte, and `[Text_Rest]` is what lies there. |
| 28       | `db "fraction %06X", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Shows the bits of three floats. |
| 45       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 50       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 51       | `lea rax, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `mov r12d, [rax+rbx*4]`                                   | It goes to the memory at the address in `rax` plus `rbx` times 4, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 53       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 54       | `mov edx, r12d`                                           | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 55       | `shr edx, 31`                                             | It moves all bits of `edx` 31 places to the right. Zeros come in at the left. Writing to `edx` sets the upper half of `rdx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 56       | `mov ecx, r12d`                                           | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 57       | `shr ecx, 23`                                             | It moves all bits of `ecx` 23 places to the right. Zeros come in at the left. That is the same as dividing by 8388608, and the rest is lost. Writing to `ecx` sets the upper half of `rcx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 58       | `and ecx, 0xFF`                                           | It keeps the bits of `ecx` where the number `0xFF` (255) also has a 1, and sets all others to 0. Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 59       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 61       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 62       | `lea rdi, [Text_Rest]`                                    | It works out the address of `Text_Rest` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 64       | `and esi, 0x7FFFFF`                                       | It keeps the bits of `esi` where the number `0x7FFFFF` (8388607) also has a 1, and sets all others to 0. Writing to `esi` sets the upper half of `rsi` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 65       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 66       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 67       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 68       | `cmp ebx, 3`                                              | It compares the number in `ebx` (4 bytes) with the number 3. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 69       | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 70       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 71       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 72       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 73       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 74       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 75       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 81       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `bits` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK060
$ nasm -f elf64 bits.asm
$ gcc bits.o -o bits
$ gdb -q ./bits
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 60 bits
```

#### Step 1 of 66, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 66, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 66, line 48: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555147     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 66, line 49: `xor ebx, ebx`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x555555555147 <main+7>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555149     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555147` and is now `0x555555555149`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 66, line 51: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555149 <main.main_Next>:    lea    rax,[rip+0x2ec0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555150     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558010`. `rip` was `0x555555555149` and is now `0x555555555150`. The instruction is 7 bytes long (`48 8d 05 c0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 66, line 52: `mov r12d, [rax+rbx*4]`

*load the bits, not the number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+7>:    mov    r12d,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Next+11>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `0`. It calculates `rax+rbx*4` and gets `0x555555558010`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `r12d`. The number is `0x3f800000`. Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x3f800000`. `rip` was `0x555555555150` and is now `0x555555555154`. The instruction is 4 bytes long (`44 8b 24 98`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Numbers`): `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a number that is `0x3f800000`.

#### Step 7 of 66, line 53: `mov esi, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+11>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x3f800000         1065353216             es     0x0                0
* rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Next+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0x3f800000`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x3f800000`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 66, line 54: `mov edx, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next+14>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x3f800000         1065353216             r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Next+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0x3f800000`. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x3f800000`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 66, line 55: `shr edx, 31`

*keep only the sign*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next+17>:    shr    edx,0x1f
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515d     <main.main_Next+20>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It moves all bits of `edx` 31 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0011 1111 1000 0000 0000 0000 0000 0000 before = 0x3f8000000000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rdx` was `0x3f800000` and is now `0x0`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`c1 ea 1f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 66, line 56: `mov ecx, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+20>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3f800000         1065353216             r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Next+23>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0x3f800000`. Before, `ecx` held `0x55557dc0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x3f800000`. `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 66, line 57: `shr ecx, 23`

*move the exponent to the right*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next+23>:    shr    ecx,0x17
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x7f               127                    r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Next+26>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It moves all bits of `ecx` 23 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0011 1111 1000 0000 0000 0000 0000 0000 before = 0x3f8000000000 0000 0000 0000 0000 0000 0111 1111 after = 127`
- **Registers:**  `rcx` was `0x3f800000` and is now `0x7f`. `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`c1 e9 17`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 66, line 58: `and ecx, 0xFF`

*keep its 8 bits*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+26>:    and    ecx,0xff
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7f               127                    r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+32>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0111 1111 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0000 0000 0111 1111 result = 127`
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555169`. The instruction is 6 bytes long (`81 e1 ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 66, line 59: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+32>:    lea    rdi,[rip+0x2eac]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7f               127                    r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+39>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x55555555801c`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`48 8d 3d ac 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 66, line 60: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+39>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7f               127                    r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Next+41>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 66, line 61: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+41>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Next+46>   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x7f` and is now `0x0`. `rsi` was `0x3f800000` and is now `0x7fffffffe800`. `rdi` was `0x55555555801c` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x20`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555172` and is now `0x555555555177`. The instruction is 5 bytes long (`e8 b9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 66, line 62: `lea rdi, [Text_Rest]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+46>:    lea    rdi,[rip+0x2ebc]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Next+53>   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_Rest`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d bc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 66, line 63: `mov esi, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+53>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
* rsi 0x3f800000         1065353216             r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Next+56>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0x3f800000`. Before, `esi` held `0xffffe800` (with a sign that is -6144). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x3f800000`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 66, line 64: `and esi, 0x7FFFFF`

*keep the lowest 23 bits*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Next+56>:    and    esi,0x7fffff
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <main.main_Next+62>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0011 1111 1000 0000 0000 0000 0000 0000 first0000 0000 0111 1111 1111 1111 1111 1111 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rsi` was `0x3f800000` and is now `0x0`. `rip` was `0x555555555181` and is now `0x555555555187`. The instruction is 6 bytes long (`81 e6 ff ff 7f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 66, line 65: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Next+62>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <main.main_Next+64>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 66, line 66: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+64>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518e     <main.main_Next+69>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x10`. `rsi` was `0x0` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `r8` was `0x20` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555189` and is now `0x55555555518e`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 66, line 67: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Next+69>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555190     <main.main_Next+71>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x55555555518e` and is now `0x555555555190`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 66, line 68: `cmp ebx, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Next+71>:    cmp    ebx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555193     <main.main_Next+74>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `3`. Secretly it subtracts: 1 − 3 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555190` and is now `0x555555555193`. The instruction is 3 bytes long (`83 fb 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 66, line 69: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555193 <main.main_Next+74>:    jl     0x555555555149 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555149     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555193` and is now `0x555555555149`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 66, line 51: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555149 <main.main_Next>:    lea    rax,[rip+0x2ec0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3f800000         1065353216             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555150     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x10` and is now `0x555555558010`. `rip` was `0x555555555149` and is now `0x555555555150`. The instruction is 7 bytes long (`48 8d 05 c0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 66, line 52: `mov r12d, [rax+rbx*4]`

*load the bits, not the number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+7>:    mov    r12d,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x20    0xc0
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xc0200000         3223322624             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x20    0xc0
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `1`. It calculates `rax+rbx*4` and gets `0x555555558014`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `r12d`. The number is `0xc0200000`. Before, `r12d` held `0x3f800000`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x3f800000` and is now `0xc0200000`. `rip` was `0x555555555150` and is now `0x555555555154`. The instruction is 4 bytes long (`44 8b 24 98`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Numbers+4`): `00 00 20 c0`. The lowest byte stands first. Reading does not change them. As a number that is `0xc0200000`.

#### Step 26 of 66, line 53: `mov esi, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+11>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
* rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0xc0200000`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0xc0200000`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 66, line 54: `mov edx, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next+14>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xc0200000         3223322624             r12 0xc0200000         3223322624             es     0x0                0
  rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0xc0200000`. Before, `edx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xc0200000`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 66, line 55: `shr edx, 31`

*keep only the sign*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next+17>:    shr    edx,0x1f
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515d     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It moves all bits of `edx` 31 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1100 0000 0010 0000 0000 0000 0000 0000 before = 0xc02000000000 0000 0000 0000 0000 0000 0000 0001 after = 1`
- **Registers:**  `rdx` was `0xc0200000` and is now `0x1`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`c1 ea 1f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 66, line 56: `mov ecx, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+20>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0xc0200000         3223322624             r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0xc0200000`. Before, `ecx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xc0200000`. `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 66, line 57: `shr ecx, 23`

*move the exponent to the right*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next+23>:    shr    ecx,0x17
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x180              384                    r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It moves all bits of `ecx` 23 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1100 0000 0010 0000 0000 0000 0000 0000 before = 0xc02000000000 0000 0000 0000 0000 0001 1000 0000 after = 384`
- **Registers:**  `rcx` was `0xc0200000` and is now `0x180`. `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`c1 e9 17`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 66, line 58: `and ecx, 0xFF`

*keep its 8 bits*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+26>:    and    ecx,0xff
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x80               128                    r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0001 1000 0000 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0000 0000 1000 0000 result = 128`
- **Registers:**  `rcx` was `0x180` and is now `0x80`. `rip` was `0x555555555163` and is now `0x555555555169`. The instruction is 6 bytes long (`81 e1 ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 66, line 59: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+32>:    lea    rdi,[rip+0x2eac]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x80               128                    r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+39>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801c`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`48 8d 3d ac 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 66, line 60: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+39>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x80               128                    r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Next+41>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 66, line 61: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+41>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Next+46>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x80` and is now `0x0`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0xc0200000` and is now `0x7fffffffe801`. `rdi` was `0x55555555801c` and is now `0x7fffffffe7d0`. `rip` was `0x555555555172` and is now `0x555555555177`. The instruction is 5 bytes long (`e8 b9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 66, line 62: `lea rdi, [Text_Rest]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+46>:    lea    rdi,[rip+0x2ebc]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Next+53>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_Rest`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d bc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 66, line 63: `mov esi, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+53>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
* rsi 0xc0200000         3223322624             r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Next+56>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0xc0200000`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0xc0200000`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 66, line 64: `and esi, 0x7FFFFF`

*keep the lowest 23 bits*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Next+56>:    and    esi,0x7fffff
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
* rsi 0x200000           2097152                r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <main.main_Next+62>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `1100 0000 0010 0000 0000 0000 0000 0000 first0000 0000 0111 1111 1111 1111 1111 1111 second0000 0000 0010 0000 0000 0000 0000 0000 result = 2097152`
- **Registers:**  `rsi` was `0xc0200000` and is now `0x200000`. `rip` was `0x555555555181` and is now `0x555555555187`. The instruction is 6 bytes long (`81 e6 ff ff 7f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 66, line 65: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Next+62>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0x200000           2097152                r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <main.main_Next+64>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 66, line 66: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+64>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518e     <main.main_Next+69>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x10`. `rsi` was `0x200000` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `rip` was `0x555555555189` and is now `0x55555555518e`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 66, line 67: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Next+69>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555190     <main.main_Next+71>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x55555555518e` and is now `0x555555555190`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 66, line 68: `cmp ebx, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Next+71>:    cmp    ebx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555193     <main.main_Next+74>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `3`. Secretly it subtracts: 2 − 3 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555190` and is now `0x555555555193`. The instruction is 3 bytes long (`83 fb 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 66, line 69: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555193 <main.main_Next+74>:    jl     0x555555555149 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555149     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555193` and is now `0x555555555149`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 66, line 51: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555149 <main.main_Next>:    lea    rax,[rip+0x2ec0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc0200000         3223322624             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555150     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x10` and is now `0x555555558010`. `rip` was `0x555555555149` and is now `0x555555555150`. The instruction is 7 bytes long (`48 8d 05 c0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 66, line 52: `mov r12d, [rax+rbx*4]`

*load the bits, not the number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+7>:    mov    r12d,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x555555558018
0x555555558018:    0xcd    0xcc    0xcc    0x3d
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `2`. It calculates `rax+rbx*4` and gets `0x555555558018`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `r12d`. The number is `0x3dcccccd`. Before, `r12d` held `0xc0200000`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xc0200000` and is now `0x3dcccccd`. `rip` was `0x555555555150` and is now `0x555555555154`. The instruction is 4 bytes long (`44 8b 24 98`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+8`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a number that is `0x3dcccccd`.

#### Step 45 of 66, line 53: `mov esi, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+11>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
* rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0x3dcccccd`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x3dcccccd`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 66, line 54: `mov edx, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next+14>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x3dcccccd         1036831949             r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0x3dcccccd`. Before, `edx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x3dcccccd`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 66, line 55: `shr edx, 31`

*keep only the sign*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next+17>:    shr    edx,0x1f
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515d     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It moves all bits of `edx` 31 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0011 1101 1100 1100 1100 1100 1100 1101 before = 0x3dcccccd0000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rdx` was `0x3dcccccd` and is now `0x0`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`c1 ea 1f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 66, line 56: `mov ecx, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+20>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
* rcx 0x3dcccccd         1036831949             r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0x3dcccccd`. Before, `ecx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3dcccccd`. `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 66, line 57: `shr ecx, 23`

*move the exponent to the right*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next+23>:    shr    ecx,0x17
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
* rcx 0x7b               123                    r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It moves all bits of `ecx` 23 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0011 1101 1100 1100 1100 1100 1100 1101 before = 0x3dcccccd0000 0000 0000 0000 0000 0000 0111 1011 after = 123`
- **Registers:**  `rcx` was `0x3dcccccd` and is now `0x7b`. `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`c1 e9 17`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 66, line 58: `and ecx, 0xFF`

*keep its 8 bits*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+26>:    and    ecx,0xff
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7b               123                    r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0111 1011 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0000 0000 0111 1011 result = 123`
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555169`. The instruction is 6 bytes long (`81 e1 ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 66, line 59: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+32>:    lea    rdi,[rip+0x2eac]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7b               123                    r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+39>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801c`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`48 8d 3d ac 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 66, line 60: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+39>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7b               123                    r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Next+41>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 66, line 61: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+41>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Next+46>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x7b` and is now `0x0`. `rsi` was `0x3dcccccd` and is now `0x7fffffffe801`. `rdi` was `0x55555555801c` and is now `0x7fffffffe7d0`. `rip` was `0x555555555172` and is now `0x555555555177`. The instruction is 5 bytes long (`e8 b9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 66, line 62: `lea rdi, [Text_Rest]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+46>:    lea    rdi,[rip+0x2ebc]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Next+53>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_Rest`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d bc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 66, line 63: `mov esi, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+53>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
* rsi 0x3dcccccd         1036831949             r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Next+56>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0x3dcccccd`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x3dcccccd`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 66, line 64: `and esi, 0x7FFFFF`

*keep the lowest 23 bits*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Next+56>:    and    esi,0x7fffff
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
* rsi 0x4ccccd           5033165                r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <main.main_Next+62>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0011 1101 1100 1100 1100 1100 1100 1101 first0000 0000 0111 1111 1111 1111 1111 1111 second0000 0000 0100 1100 1100 1100 1100 1101 result = 5033165`
- **Registers:**  `rsi` was `0x3dcccccd` and is now `0x4ccccd`. `rip` was `0x555555555181` and is now `0x555555555187`. The instruction is 6 bytes long (`81 e6 ff ff 7f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 66, line 65: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Next+62>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x4ccccd           5033165                r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <main.main_Next+64>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 66, line 66: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+64>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518e     <main.main_Next+69>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x10`. `rsi` was `0x4ccccd` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `rip` was `0x555555555189` and is now `0x55555555518e`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 66, line 67: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Next+69>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555190     <main.main_Next+71>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x55555555518e` and is now `0x555555555190`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 66, line 68: `cmp ebx, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Next+71>:    cmp    ebx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555193     <main.main_Next+74>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `3`. Secretly it subtracts: 3 − 3 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555190` and is now `0x555555555193`. The instruction is 3 bytes long (`83 fb 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 66, line 69: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555193 <main.main_Next+74>:    jl     0x555555555149 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555195     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555193` and is now `0x555555555195`. The instruction is 2 bytes long (`7c b4`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 66, line 71: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555197     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x555555555195` and is now `0x555555555197`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 66, line 72: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3dcccccd         1036831949             es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555519b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555197` and is now `0x55555555519b`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 66, line 73: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519b <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0x3dcccccd` and is now `0x7fffffffeaf8`. `rip` was `0x55555555519b` and is now `0x55555555519d`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 66, line 74: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555519e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x3` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555519d` and is now `0x55555555519e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 66, line 75: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555519e <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x06a60952113f4187
(gdb) x/57xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x555555558018:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x555555558020:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x555555558030:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x555555558038:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x555555558040:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x555555558048:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555519e` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 4 to 11 of the 11 steps of `convert`.** You find all of them in the extra book [43-floats.pdf](../textbook/steps/43-floats.pdf).

---

## More Programs

The extra book [43-floats.pdf](../textbook/steps/43-floats.pdf) shows the steps of the other programs of this chapter, too: `average` (29), `broken` (10), `fall` (106), `far` (20), `fixed` (11), `order` (11).

[Back to Week 60](WEEK060.md)
