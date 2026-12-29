# Week 84a: Every Line and Every Step in GDB

This is the second notebook of [Week 84](WEEK084.md), *Floors and Ceilings: The Shape of a Leaf and Drawing It*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 83a](../WEEK083/WEEK083a.md) has stopped. There you also find the source code of `where`, and the way into `gdb`.

#### Step 63 of 100, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+44>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722       * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe680`. `r10` was `0x555555932630` and is now `0x0`. `rip` was `0x555555562c2b` and is now `0x555555562c30`. The instruction is 5 bytes long (`e8 50 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 100, line 79: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next+49>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e2062     93824993861730         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c34     <main.main_Next+53>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `rbx` held `0x5555556e205a`. The processor calculates 0x5555556e205a + 8 = 0x5555556e2062 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e205a` and is now `0x5555556e2062`. `rip` was `0x555555562c30` and is now `0x555555562c34`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 100, line 80: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+53>:    lea    rax,[rip+0x17f437]        # 0x5555556e2072
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3b     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2072` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2072`. `rip` was `0x555555562c34` and is now `0x555555562c3b`. The instruction is 7 bytes long (`48 8d 05 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 100, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+60>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3e     <main.main_Next+63>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2062`, with `rax`, which holds `0x5555556e2072`. Secretly it subtracts: 0x5555556e2062 − 0x5555556e2072 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 100, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Next+63>:    jb     0x555555562bff <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bff     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c3e` and is now `0x555555562bff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 100, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2062
0x5555556e2062:    0x00    0x00    0x9e    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c03     <main.main_Next+4>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2062
0x5555556e2062:    0x00    0x00    0x9e    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x449e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x449e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x449e0000, 0x0, 0x0, 0x0}, v2_double = {0x449e0000, 0x0}, v16_int8 = {0x0, 0x0, 0x9e, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x449e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x449e0000, 0x0, 0x0, 0x0}, v2_int64 = {0x449e0000, 0x0}, uint128 = 0x449e0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2062`. That is the address: `0x5555556e2062`. That is the place that we call `Places+32`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 1264. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bff` and is now `0x555555562c03`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2062` (`Places+32`): `00 00 9e 44`. The lowest byte stands first. Reading does not change them. As a float that is 1264.

#### Step 69 of 100, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e2066
0x5555556e2066:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main.main_Next+9>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2066
0x5555556e2066:    0x00    0x00    0x80    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43800000, 0x0, 0x0, 0x0}, v2_double = {0x43800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43800000, 0x0, 0x0, 0x0}, v2_int64 = {0x43800000, 0x0}, uint128 = 0x43800000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2062`. It calculates `rbx+0x4` and gets `0x5555556e2066`. That is the place that we call `Places+36`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 256. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c08`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2066` (`Places+36`): `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 70 of 100, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+9>:    call   0x555555563860 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x55555592eae8     93824996272872         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730       * r10 0x555555932840     93824996288576         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x55555593045e     93824996279390         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0d     <main.main_Next+14>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46000000, 0x0, 0x0, 0x0}, v2_double = {0x46000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46000000, 0x0, 0x0, 0x0}, v2_int64 = {0x46000000, 0x0}, uint128 = 0x46000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v8_half = {0x0, 0x4300, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_float = {0x43000000, 0x80000043, 0x27, 0x1501c0}, v2_double = {0x8000004343000000, 0x1501c000000027}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x43, 0x0, 0x0, 0x80, 0x27, 0x0, 0x0, 0x0, 0xc0, 0x1, 0x15, 0x0}, v8_int16 = {0x0, 0x4300, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_int32 = {0x43000000, 0x80000043, 0x27, 0x1501c0}, v2_int64 = {0x8000004343000000, 0x1501c000000027}, uint128 = 0x1501c0000000278000004343000000}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555592eae8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5555556e2072` and is now `0x55555592eae8`. `rdi` was `0x7fffffffe680` and is now `0x55555593045e`. `r10` was `0x0` and is now `0x555555932840`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 53 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 100, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555592eae8     93824996272872         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x555555932840     93824996288576         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x55555593045e     93824996279390         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c10     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x55555592eae8`. Before, `r12` held `0x55555592eab0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x55555592eab0` and is now `0x55555592eae8`. `rip` was `0x555555562c0d` and is now `0x555555562c10`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 100, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Next+17>:    lea    rdi,[rip+0x17f410]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0x55555592eae8     93824996272872         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x555555932840     93824996288576         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c17     <main.main_Next+24>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x55555593045e` and is now `0x5555556e2027`. `rip` was `0x555555562c10` and is now `0x555555562c17`. The instruction is 7 bytes long (`48 8d 3d 10 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 100, line 74: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Next+24>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2062
0x5555556e2062:    0x00    0x00    0x9e    0x44
(gdb) stepi
(gdb) info registers
  rax 0x55555592eae8     93824996272872         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x555555932840     93824996288576         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next+28>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2062
0x5555556e2062:    0x00    0x00    0x9e    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x4093c000, 0x0, 0x0}, v2_double = {0x4093c00000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc0, 0x93, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x4093c000, 0x0, 0x0}, v2_int64 = {0x4093c00000000000, 0x0}, uint128 = 0x4093c00000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2062`. That is the address: `0x5555556e2062`. That is the place that we call `Places+32`. It makes a double (8 bytes) from the float 1264. The result is 1264. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1b`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2062` (`Places+32`): `00 00 9e 44`. The lowest byte stands first. Reading does not change them. As a float that is 1264.

#### Step 74 of 100, line 75: `cvtss2sd xmm1, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+28>:    cvtss2sd xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e2066
0x5555556e2066:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x55555592eae8     93824996272872         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x555555932840     93824996288576         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+33>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2066
0x5555556e2066:    0x00    0x00    0x80    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40700000, 0x0, 0x0}, v2_double = {0x4070000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40700000, 0x0, 0x0}, v2_int64 = {0x4070000000000000, 0x0}, uint128 = 0x4070000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2062`. It calculates `rbx+0x4` and gets `0x5555556e2066`. That is the place that we call `Places+36`. It makes a double (8 bytes) from the float 256. The result is 256. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`f3 0f 5a 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2066` (`Places+36`): `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 75 of 100, line 76: `cvtss2sd xmm2, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [r12]
(gdb) x/4xb 0x55555592eae8
0x55555592eae8:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x55555592eae8     93824996272872         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x555555932840     93824996288576         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c26     <main.main_Next+39>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555592eae8
0x55555592eae8:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0x0, 0x40580000, 0xffff0000, 0xffff0000}, v2_double = {0x4058000000000000, 0xffff0000ffff0000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0x0, 0x40580000, 0xffff0000, 0xffff0000}, v2_int64 = {0x4058000000000000, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff00004058000000000000}
```

- **What:** First the processor works out the address. `r12` holds `0x55555592eae8`. That is the address: `0x55555592eae8`. It makes a double (8 bytes) from the float 96. The result is 96. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c26`. The instruction is 6 bytes long (`f3 41 0f 5a 14 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555592eae8`: `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 76 of 100, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+39>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730         r10 0x555555932840     93824996288576         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2b     <main.main_Next+44>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x5592eae8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x55555592eae8` and is now `0x3`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 100, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+44>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2062     93824993861730       * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe680`. `r10` was `0x555555932840` and is now `0x0`. `rip` was `0x555555562c2b` and is now `0x555555562c30`. The instruction is 5 bytes long (`e8 50 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 100, line 79: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next+49>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e206a     93824993861738         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c34     <main.main_Next+53>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `rbx` held `0x5555556e2062`. The processor calculates 0x5555556e2062 + 8 = 0x5555556e206a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2062` and is now `0x5555556e206a`. `rip` was `0x555555562c30` and is now `0x555555562c34`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 100, line 80: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+53>:    lea    rax,[rip+0x17f437]        # 0x5555556e2072
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3b     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2072` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2072`. `rip` was `0x555555562c34` and is now `0x555555562c3b`. The instruction is 7 bytes long (`48 8d 05 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 100, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+60>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3e     <main.main_Next+63>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e206a`, with `rax`, which holds `0x5555556e2072`. Secretly it subtracts: 0x5555556e206a − 0x5555556e2072 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 100, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Next+63>:    jb     0x555555562bff <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bff     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c3e` and is now `0x555555562bff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 100, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e206a
0x5555556e206a:    0x00    0x80    0xbb    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c03     <main.main_Next+4>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e206a
0x5555556e206a:    0x00    0x80    0xbb    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8000, 0x44bb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x44bb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44bb8000, 0x0, 0x0, 0x0}, v2_double = {0x44bb8000, 0x0}, v16_int8 = {0x0, 0x80, 0xbb, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x8000, 0x44bb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44bb8000, 0x0, 0x0, 0x0}, v2_int64 = {0x44bb8000, 0x0}, uint128 = 0x44bb8000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e206a`. That is the address: `0x5555556e206a`. That is the place that we call `Places+40`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 1500. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bff` and is now `0x555555562c03`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e206a` (`Places+40`): `00 80 bb 44`. The lowest byte stands first. Reading does not change them. As a float that is 1500.

#### Step 83 of 100, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e206e
0x5555556e206e:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main.main_Next+9>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e206e
0x5555556e206e:    0x00    0x00    0x48    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e206a`. It calculates `rbx+0x4` and gets `0x5555556e206e`. That is the place that we call `Places+44`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c08`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e206e` (`Places+44`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 84 of 100, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+9>:    call   0x555555563860 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x55555592eb20     93824996272928         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738       * r10 0x555555932990     93824996288912         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eae8     93824996272872         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x555555930386     93824996279174         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0d     <main.main_Next+14>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc4c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc4c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4c00000, 0x0, 0x0, 0x0}, v2_double = {0xc4c00000, 0x0}, v16_int8 = {0x0, 0x0, 0xc0, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc4c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4c00000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4c00000, 0x0}, uint128 = 0xc4c00000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v8_half = {0x0, 0x0, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_float = {0x0, 0x80000043, 0x27, 0x1501c0}, v2_double = {0x8000004300000000, 0x1501c000000027}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x80, 0x27, 0x0, 0x0, 0x0, 0xc0, 0x1, 0x15, 0x0}, v8_int16 = {0x0, 0x0, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_int32 = {0x0, 0x80000043, 0x27, 0x1501c0}, v2_int64 = {0x8000004300000000, 0x1501c000000027}, uint128 = 0x1501c0000000278000004300000000}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555592eb20`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5555556e2072` and is now `0x55555592eb20`. `rdi` was `0x7fffffffe680` and is now `0x555555930386`. `r10` was `0x0` and is now `0x555555932990`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 53 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 100, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555592eb20     93824996272928         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x555555932990     93824996288912         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x555555930386     93824996279174         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c10     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x55555592eb20`. Before, `r12` held `0x55555592eae8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x55555592eae8` and is now `0x55555592eb20`. `rip` was `0x555555562c0d` and is now `0x555555562c10`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 100, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Next+17>:    lea    rdi,[rip+0x17f410]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0x55555592eb20     93824996272928         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x555555932990     93824996288912         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c17     <main.main_Next+24>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x555555930386` and is now `0x5555556e2027`. `rip` was `0x555555562c10` and is now `0x555555562c17`. The instruction is 7 bytes long (`48 8d 3d 10 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 100, line 74: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Next+24>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e206a
0x5555556e206a:    0x00    0x80    0xbb    0x44
(gdb) stepi
(gdb) info registers
  rax 0x55555592eb20     93824996272928         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x555555932990     93824996288912         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next+28>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e206a
0x5555556e206a:    0x00    0x80    0xbb    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40977000, 0x0, 0x0}, v2_double = {0x4097700000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x97, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40977000, 0x0, 0x0}, v2_int64 = {0x4097700000000000, 0x0}, uint128 = 0x4097700000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e206a`. That is the address: `0x5555556e206a`. That is the place that we call `Places+40`. It makes a double (8 bytes) from the float 1500. The result is 1500. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1b`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e206a` (`Places+40`): `00 80 bb 44`. The lowest byte stands first. Reading does not change them. As a float that is 1500.

#### Step 88 of 100, line 75: `cvtss2sd xmm1, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+28>:    cvtss2sd xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e206e
0x5555556e206e:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x55555592eb20     93824996272928         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x555555932990     93824996288912         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+33>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e206e
0x5555556e206e:    0x00    0x00    0x48    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40690000, 0x0, 0x0}, v2_double = {0x4069000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x69, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40690000, 0x0, 0x0}, v2_int64 = {0x4069000000000000, 0x0}, uint128 = 0x4069000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e206a`. It calculates `rbx+0x4` and gets `0x5555556e206e`. That is the place that we call `Places+44`. It makes a double (8 bytes) from the float 200. The result is 200. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`f3 0f 5a 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e206e` (`Places+44`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 89 of 100, line 76: `cvtss2sd xmm2, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [r12]
(gdb) x/4xb 0x55555592eb20
0x55555592eb20:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x55555592eb20     93824996272928         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x555555932990     93824996288912         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c26     <main.main_Next+39>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555592eb20
0x55555592eb20:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0x0, 0x40580000, 0xffff0000, 0xffff0000}, v2_double = {0x4058000000000000, 0xffff0000ffff0000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0x0, 0x40580000, 0xffff0000, 0xffff0000}, v2_int64 = {0x4058000000000000, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff00004058000000000000}
```

- **What:** First the processor works out the address. `r12` holds `0x55555592eb20`. That is the address: `0x55555592eb20`. It makes a double (8 bytes) from the float 96. The result is 96. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c26`. The instruction is 6 bytes long (`f3 41 0f 5a 14 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555592eb20`: `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 90 of 100, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+39>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738         r10 0x555555932990     93824996288912         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2b     <main.main_Next+44>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x5592eb20`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x55555592eb20` and is now `0x3`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 100, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+44>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e206a     93824993861738       * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe680`. `r10` was `0x555555932990` and is now `0x0`. `rip` was `0x555555562c2b` and is now `0x555555562c30`. The instruction is 5 bytes long (`e8 50 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 100, line 79: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next+49>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e2072     93824993861746         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c34     <main.main_Next+53>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `rbx` held `0x5555556e206a`. The processor calculates 0x5555556e206a + 8 = 0x5555556e2072 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e206a` and is now `0x5555556e2072`. `rip` was `0x555555562c30` and is now `0x555555562c34`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 100, line 80: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+53>:    lea    rax,[rip+0x17f437]        # 0x5555556e2072
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2072     93824993861746         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3b     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2072` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2072`. `rip` was `0x555555562c34` and is now `0x555555562c3b`. The instruction is 7 bytes long (`48 8d 05 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 100, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+60>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2072     93824993861746         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3e     <main.main_Next+63>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2072`, with `rax`, which holds `0x5555556e2072`. Secretly it subtracts: 0x5555556e2072 − 0x5555556e2072 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 100, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Next+63>:    jb     0x555555562bff <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2072     93824993861746         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c40     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c3e` and is now `0x555555562c40`. The instruction is 2 bytes long (`72 bf`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 100, line 84: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2072     93824993861746         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c42     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x556e2072`.
- **Registers:**  `rax` was `0x5555556e2072` and is now `0x0`. `rip` was `0x555555562c40` and is now `0x555555562c42`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 100, line 85: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2072     93824993861746         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eb20     93824996272928         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555562c46     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001ffffe9b8
0x7fffffffe898:    0x0000555555562bd0    0x00007fffffffe8d0
```

- **What:** `rsp` held `0x7fffffffe860`. The processor calculates 0x7fffffffe860 + 8 = 0x7fffffffe868 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe868`. `rip` was `0x555555562c42` and is now `0x555555562c46`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 98 of 100, line 86: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c46 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2072     93824993861746         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c48     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
0x7fffffffe8a0:    0x00007fffffffe8d0    0x00007ffff7ab3eff
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9a8`. Then `rsp` becomes 8 larger: `0x7fffffffe868` becomes `0x7fffffffe870`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `r12` was `0x55555592eb20` and is now `0x7fffffffe9a8`. `rip` was `0x555555562c46` and is now `0x555555562c48`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `a8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 99 of 100, line 87: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c48 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555562c49     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001ffffe9b8
0x7fffffffe898:    0x0000555555562bd0    0x00007fffffffe8d0
0x7fffffffe8a8:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe870` becomes `0x7fffffffe878`.
- **Registers:**  `rbx` was `0x5555556e2072` and is now `0x0`. `rsp` was `0x7fffffffe870` and is now `0x7fffffffe878`. `rip` was `0x555555562c48` and is now `0x555555562c49`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe870`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 100 of 100, line 88: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
0x7fffffffe8a0:    0x00007fffffffe8d0    0x00007ffff7ab3eff
0x7fffffffe8b0:    0x0000000000000000    0xab213f6f57325748
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `rip` was `0x555555562c49` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `rooms.asm`: the source code

```nasm
;
; FILE: rooms.asm
;
; DESCRIPTION:
; The whole map with floors and ceilings.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Rooms", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        600.0, 60.0, 56.0                                   ; X, Y and height
  dd        35.0                                                ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Flies through the finished rooms.
;
; @details Walls, floors and ceilings come from the map alone.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rdi, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       edi, KEY_LEFT                                       ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       edi, KEY_RIGHT                                      ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       edi, KEY_UP                                         ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_World                                         ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_World:
  call      Set_View                                            ; make the three arrows
  call      Start_View                                          ; now corners are places on the map
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_View                                           ; now corners are pixels again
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
| 18       | `extern Draw_Floors`                                      | `Draw_Floors` is not in this file. The linker finds it in another file. |
| 19       | `extern Draw_Walls`                                       | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 20       | `extern Eye`                                              | `Eye` is not in this file. The linker finds it in a library. |
| 21       | `extern Eye_Angle`                                        | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 22       | `extern IsKeyDown`                                        | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 23       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Pictures`                                    | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 26       | `extern Make_Floors`                                      | `Make_Floors` is not in this file. The linker finds it in another file. |
| 27       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 28       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 29       | `extern Set_View`                                         | `Set_View` is not in this file. The linker finds it in another file. |
| 30       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 31       | `extern Start_View`                                       | `Start_View` is not in this file. The linker finds it in another file. |
| 32       | `extern Step`                                             | `Step` is not in this file. The linker finds it in a library. |
| 33       | `extern Stop_View`                                        | `Stop_View` is not in this file. The linker finds it in another file. |
| 34       | `extern To_Front`                                         | `To_Front` is not in this file. The linker finds it in a library. |
| 36       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 38       | `KEY_RIGHT equ 262`                                       | It gives a number a name: `KEY_RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 39       | `KEY_LEFT equ 263`                                        | It gives a number a name: `KEY_LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 40       | `KEY_UP equ 265`                                          | It gives a number a name: `KEY_UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 46       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 47       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 48       | `db "Rooms", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 50       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 52       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 54       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 56       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 57       | `Start_Eye:`                                              | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 58       | `dd 600.0, 60.0, 56.0`                                    | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 59       | `dd 35.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `Turn_Speed:`                                             | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 61       | `dd 90.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 62       | `Fly_Speed:`                                              | A name for the memory that follows. In the code, `Fly_Speed` is the address of its first byte, and `[Fly_Speed]` is what lies there. |
| 63       | `dd 200.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 69       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 79       | `main:`                                                   | The function `main` begins here. What it does: Flies through the finished rooms. |
| 80       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 81       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 82       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 84       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 86       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 88       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 90       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 91       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 93       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 94       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 95       | `call Make_Floors`                                        | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 96       | `call Load_Pictures`                                      | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 97       | `movups xmm0, [Start_Eye]`                                | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 98       | `movups [Eye], xmm0`                                      | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 99       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 100      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 101      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 102      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 103      | `mov edi, KEY_LEFT`                                       | It puts the number `KEY_LEFT` (that is 263) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 104      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 105      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 106      | `jz .main_Right`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Right`. If no, it simply goes on with the next line. |
| 107      | `movss xmm0, [Turn_Speed]`                                | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 108      | `mulss xmm0, [Step]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 109      | `movss xmm1, [Eye_Angle]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 110      | `addss xmm1, xmm0`                                        | It adds the number in `xmm0` to `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 111      | `movss [Eye_Angle], xmm1`                                 | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 112      | `.main_Right:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Right`. |
| 113      | `mov edi, KEY_RIGHT`                                      | It puts the number `KEY_RIGHT` (that is 262) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 114      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 115      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 116      | `jz .main_Fly`                                            | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fly`. If no, it simply goes on with the next line. |
| 117      | `movss xmm0, [Turn_Speed]`                                | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 118      | `mulss xmm0, [Step]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 119      | `movss xmm1, [Eye_Angle]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 120      | `subss xmm1, xmm0`                                        | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 121      | `movss [Eye_Angle], xmm1`                                 | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 122      | `.main_Fly:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fly`. |
| 123      | `mov edi, KEY_UP`                                         | It puts the number `KEY_UP` (that is 265) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 124      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 125      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 126      | `jz .main_World`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_World`. If no, it simply goes on with the next line. |
| 127      | `movss xmm2, [Fly_Speed]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Fly_Speed` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 128      | `mulss xmm2, [Step]`                                      | It multiplies `xmm2` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm2`. No flag changes. |
| 129      | `movss xmm0, [To_Front]`                                  | It reads a float (4 bytes) from the memory at the place that is called `To_Front` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 130      | `mulss xmm0, xmm2`                                        | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 131      | `addss xmm0, [Eye]`                                       | It adds the number in memory at the place that is called `Eye` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 132      | `movss [Eye], xmm0`                                       | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 133      | `movss xmm0, [To_Front+4]`                                | It reads a float (4 bytes) from the memory at the address of `To_Front` plus 4 into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 134      | `mulss xmm0, xmm2`                                        | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 135      | `addss xmm0, [Eye+4]`                                     | It adds the number in memory at the address of `Eye` plus 4 to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 136      | `movss [Eye+4], xmm0`                                     | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 137      | `.main_World:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_World`. |
| 138      | `call Set_View`                                           | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 139      | `call Start_View`                                         | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 140      | `call Draw_Walls`                                         | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 141      | `call Draw_Floors`                                        | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 142      | `call Stop_View`                                          | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 143      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 144      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 145      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 146      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 147      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 148      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 149      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 150      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 156      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `rooms` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK084
$ ../engine/build.sh rooms
Built: rooms
$ gdb -q ./rooms
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562bd0 in main ()
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 84 rooms
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 92, line 81: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe8d8     140737488349400        r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x7fffffffe8c8     140737488349384        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562bd4     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe798`. The processor calculates 0x7fffffffe798 − 8 = 0x7fffffffe790 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe798` and is now `0x7fffffffe790`. `rip` was `0x555555562bd0` and is now `0x555555562bd4`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 92, line 82: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd4 <main+4>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe8d8     140737488349400        r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x7fffffffe8c8     140737488349384        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562bdb     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 92, line 83: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555564f10 <Open_Screen>
(gdb) nexti
[New LWP 101425]
[New LWP 101426]
[New LWP 101427]
[New LWP 101428]
[New LWP 101429]
[New LWP 101430]
[New LWP 101431]
[New LWP 101433]
[New LWP 101434]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe8d8` and is now `0x71c18690`. `rsi` was `0x7fffffffe8c8` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 30 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 92, line 84: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    lea    rdi,[rip+0x17f42f]        # 0x5555556e2016
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562be7     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2016` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2016`. `rip` was `0x555555562be0` and is now `0x555555562be7`. The instruction is 7 bytes long (`48 8d 3d 2f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 92, line 85: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main+23>:    call   0x555555566199 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x15cfc34ebdfc656  98230596121118294      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562bec     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5f34, 0x31, 0x3284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v8_half = {0x5f34, 0x31, 0x3284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v4_float = {0x315f34, 0x1b63284, 0x1000, 0x524c4653}, v2_double = {0x1b6328400315f34, 0x524c465300001000}, v16_int8 = {0x34, 0x5f, 0x31, 0x0, 0x84, 0x32, 0xb6, 0x1, 0x0, 0x10, 0x0, 0x0, 0x53, 0x46, 0x4c, 0x52}, v8_int16 = {0x5f34, 0x31, 0x3284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v4_int32 = {0x315f34, 0x1b63284, 0x1000, 0x524c4653}, v2_int64 = {0x1b6328400315f34, 0x524c465300001000}, uint128 = 0x524c46530000100001b6328400315f34}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5f35, 0x31, 0x5284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v8_half = {0x5f35, 0x31, 0x5284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v4_float = {0x315f35, 0x1b65284, 0x1000, 0x524c4653}, v2_double = {0x1b6528400315f35, 0x524c465300001000}, v16_int8 = {0x35, 0x5f, 0x31, 0x0, 0x84, 0x52, 0xb6, 0x1, 0x0, 0x10, 0x0, 0x0, 0x53, 0x46, 0x4c, 0x52}, v8_int16 = {0x5f35, 0x31, 0x5284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v4_int32 = {0x315f35, 0x1b65284, 0x1000, 0x524c4653}, v2_int64 = {0x1b6528400315f35, 0x524c465300001000}, uint128 = 0x524c46530000100001b6528400315f35}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x535f}, v8_half = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x535f}, v4_float = {0x444e, 0x1b66284, 0x0, 0x535f3246}, v2_double = {0x1b662840000444e, 0x535f324600000000}, v16_int8 = {0x4e, 0x44, 0x0, 0x0, 0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x32, 0x5f, 0x53}, v8_int16 = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x535f}, v4_int32 = {0x444e, 0x1b66284, 0x0, 0x535f3246}, v2_int64 = {0x1b662840000444e, 0x535f324600000000}, uint128 = 0x535f32460000000001b662840000444e}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x535f}, v8_half = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x535f}, v4_float = {0x444e, 0x1b66284, 0x0, 0x535f3346}, v2_double = {0x1b662840000444e, 0x535f334600000000}, v16_int8 = {0x4e, 0x44, 0x0, 0x0, 0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x33, 0x5f, 0x53}, v8_int16 = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x535f}, v4_int32 = {0x444e, 0x1b66284, 0x0, 0x535f3346}, v2_int64 = {0x1b662840000444e, 0x535f334600000000}, uint128 = 0x535f33460000000001b662840000444e}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v8_half = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v4_float = {0x1b66284, 0x0, 0x455f3346, 0x444e}, v2_double = {0x1b66284, 0x444e455f3346}, v16_int8 = {0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x33, 0x5f, 0x45, 0x4e, 0x44, 0x0, 0x0}, v8_int16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v4_int32 = {0x1b66284, 0x0, 0x455f3346, 0x444e}, v2_int64 = {0x1b66284, 0x444e455f3346}, uint128 = 0x444e455f33460000000001b66284}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x455f, 0x444e, 0x0}, v8_half = {0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x455f, 0x444e, 0x0}, v4_float = {0x1b66284, 0x0, 0x455f3246, 0x444e}, v2_double = {0x1b66284, 0x444e455f3246}, v16_int8 = {0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x32, 0x5f, 0x45, 0x4e, 0x44, 0x0, 0x0}, v8_int16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x455f, 0x444e, 0x0}, v4_int32 = {0x1b66284, 0x0, 0x455f3246, 0x444e}, v2_int64 = {0x1b66284, 0x444e455f3246}, uint128 = 0x444e455f32460000000001b66284}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3146, 0x455f, 0x444e, 0x0}, v8_half = {0x6284, 0x1b6, 0x0, 0x0, 0x3146, 0x455f, 0x444e, 0x0}, v4_float = {0x1b66284, 0x0, 0x455f3146, 0x444e}, v2_double = {0x1b66284, 0x444e455f3146}, v16_int8 = {0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x31, 0x5f, 0x45, 0x4e, 0x44, 0x0, 0x0}, v8_int16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3146, 0x455f, 0x444e, 0x0}, v4_int32 = {0x1b66284, 0x0, 0x455f3146, 0x444e}, v2_int64 = {0x1b66284, 0x444e455f3146}, uint128 = 0x444e455f31460000000001b66284}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x4284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c, 0x5f35, 0x31}, v8_half = {0x4284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c, 0x5f35, 0x31}, v4_float = {0x1b64284, 0x1000, 0x524c4653, 0x315f35}, v2_double = {0x100001b64284, 0x315f35524c4653}, v16_int8 = {0x84, 0x42, 0xb6, 0x1, 0x0, 0x10, 0x0, 0x0, 0x53, 0x46, 0x4c, 0x52, 0x35, 0x5f, 0x31, 0x0}, v8_int16 = {0x4284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c, 0x5f35, 0x31}, v4_int32 = {0x1b64284, 0x1000, 0x524c4653, 0x315f35}, v2_int64 = {0x100001b64284, 0x315f35524c4653}, uint128 = 0x315f35524c46530000100001b64284}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2016` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x15cfc34ebdfc656`. `r11` was `0x206` and is now `0x0`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 ad 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 92, line 86: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bec <main+28>:    lea    rdi,[rip+0x17f439]        # 0x5555556e202c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x15cfc34ebdfc656  98230596121118294      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202c     93824993861676         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562bf3     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202c` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x5555556e202c`. `rip` was `0x555555562bec` and is now `0x555555562bf3`. The instruction is 7 bytes long (`48 8d 3d 39 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 92, line 87: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main+35>:    call   0x555555566199 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x15cfc34ebdfc656  98230596121118294      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbffff8e4     140736414611684        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4e52, 0x4147, 0x3133, 0x29d6, 0x442, 0x1000, 0x0, 0x574f}, v8_half = {0x4e52, 0x4147, 0x3133, 0x29d6, 0x442, 0x1000, 0x0, 0x574f}, v4_float = {0x41474e52, 0x29d63133, 0x10000442, 0x574f0000}, v2_double = {0x29d6313341474e52, 0x574f000010000442}, v16_int8 = {0x52, 0x4e, 0x47, 0x41, 0x33, 0x31, 0xd6, 0x29, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57}, v8_int16 = {0x4e52, 0x4147, 0x3133, 0x29d6, 0x442, 0x1000, 0x0, 0x574f}, v4_int32 = {0x41474e52, 0x29d63133, 0x10000442, 0x574f0000}, v2_int64 = {0x29d6313341474e52, 0x574f000010000442}, uint128 = 0x574f00001000044229d6313341474e52}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4e52, 0x4147, 0x3333, 0x49d6, 0x442, 0x1000, 0x0, 0x574f}, v8_half = {0x4e52, 0x4147, 0x3333, 0x49d6, 0x442, 0x1000, 0x0, 0x574f}, v4_float = {0x41474e52, 0x49d63333, 0x10000442, 0x574f0000}, v2_double = {0x49d6333341474e52, 0x574f000010000442}, v16_int8 = {0x52, 0x4e, 0x47, 0x41, 0x33, 0x33, 0xd6, 0x49, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57}, v8_int16 = {0x4e52, 0x4147, 0x3333, 0x49d6, 0x442, 0x1000, 0x0, 0x574f}, v4_int32 = {0x41474e52, 0x49d63333, 0x10000442, 0x574f0000}, v2_int64 = {0x49d6333341474e52, 0x574f000010000442}, uint128 = 0x574f00001000044249d6333341474e52}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x4e52, 0x4247, 0x3130, 0x69d6, 0x442, 0x1000, 0x0, 0x574f}, v8_half = {0x4e52, 0x4247, 0x3130, 0x69d6, 0x442, 0x1000, 0x0, 0x574f}, v4_float = {0x42474e52, 0x69d63130, 0x10000442, 0x574f0000}, v2_double = {0x69d6313042474e52, 0x574f000010000442}, v16_int8 = {0x52, 0x4e, 0x47, 0x42, 0x30, 0x31, 0xd6, 0x69, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57}, v8_int16 = {0x4e52, 0x4247, 0x3130, 0x69d6, 0x442, 0x1000, 0x0, 0x574f}, v4_int32 = {0x42474e52, 0x69d63130, 0x10000442, 0x574f0000}, v2_int64 = {0x69d6313042474e52, 0x574f000010000442}, uint128 = 0x574f00001000044269d6313042474e52}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x4e52, 0x4247, 0x3434, 0x89d6, 0x442, 0x1000, 0x0, 0x574f}, v8_half = {0x4e52, 0x4247, 0x3434, 0x89d6, 0x442, 0x1000, 0x0, 0x574f}, v4_float = {0x42474e52, 0x89d63434, 0x10000442, 0x574f0000}, v2_double = {0x89d6343442474e52, 0x574f000010000442}, v16_int8 = {0x52, 0x4e, 0x47, 0x42, 0x34, 0x34, 0xd6, 0x89, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57}, v8_int16 = {0x4e52, 0x4247, 0x3434, 0x89d6, 0x442, 0x1000, 0x0, 0x574f}, v4_int32 = {0x42474e52, 0x89d63434, 0x10000442, 0x574f0000}, v2_int64 = {0x89d6343442474e52, 0x574f000010000442}, uint128 = 0x574f00001000044289d6343442474e52}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v8_half = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v4_float = {0x442c9d6, 0x1000, 0x4e52574f, 0x34304347}, v2_double = {0x10000442c9d6, 0x343043474e52574f}, v16_int8 = {0xd6, 0xc9, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x43, 0x30, 0x34}, v8_int16 = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v4_int32 = {0x442c9d6, 0x1000, 0x4e52574f, 0x34304347}, v2_int64 = {0x10000442c9d6, 0x343043474e52574f}, uint128 = 0x343043474e52574f000010000442c9d6}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0xa9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3230}, v8_half = {0xa9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3230}, v4_float = {0x442a9d6, 0x1000, 0x4e52574f, 0x32304347}, v2_double = {0x10000442a9d6, 0x323043474e52574f}, v16_int8 = {0xd6, 0xa9, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x43, 0x30, 0x32}, v8_int16 = {0xa9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3230}, v4_int32 = {0x442a9d6, 0x1000, 0x4e52574f, 0x32304347}, v2_int64 = {0x10000442a9d6, 0x323043474e52574f}, uint128 = 0x323043474e52574f000010000442a9d6}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x89d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3333}, v8_half = {0x89d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3333}, v4_float = {0x44289d6, 0x1000, 0x4e52574f, 0x33334247}, v2_double = {0x1000044289d6, 0x333342474e52574f}, v16_int8 = {0xd6, 0x89, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x42, 0x33, 0x33}, v8_int16 = {0x89d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3333}, v4_int32 = {0x44289d6, 0x1000, 0x4e52574f, 0x33334247}, v2_int64 = {0x1000044289d6, 0x333342474e52574f}, uint128 = 0x333342474e52574f00001000044289d6}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x69d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3230}, v8_half = {0x69d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3230}, v4_float = {0x44269d6, 0x1000, 0x4e52574f, 0x32304247}, v2_double = {0x1000044269d6, 0x323042474e52574f}, v16_int8 = {0xd6, 0x69, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x42, 0x30, 0x32}, v8_int16 = {0x69d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3230}, v4_int32 = {0x44269d6, 0x1000, 0x4e52574f, 0x32304247}, v2_int64 = {0x1000044269d6, 0x323042474e52574f}, uint128 = 0x323042474e52574f00001000044269d6}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e202c` and is now `0x7fffbffff8e4`. `rip` was `0x555555562bf3` and is now `0x555555562bf8`. The instruction is 5 bytes long (`e8 a1 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 92, line 88: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e203d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x15cfc34ebdfc656  98230596121118294      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e203d     93824993861693         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562bff     <main+47>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e203d` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x7fffbffff8e4` and is now `0x5555556e203d`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 92, line 89: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562bff <main+47>:    call   0x555555566199 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x15cfc34ebdfc656  98230596121118294      cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c04     <main+52>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e203d` and is now `0x55555796b8f8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 95 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 92, line 90: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main+52>:    call   0x5555555647c0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x15cfc34ebdfc656  98230596121118294      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd183313c     140736708423996        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787bc4     93824994540484         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c09     <main+57>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b8f8` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffd183313c`. `r11` was `0x0` and is now `0x555555787bc4`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 b7 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 92, line 91: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main+57>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e204e
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x15cfc34ebdfc656  98230596121118294      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd183313c     140736708423996        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787bc4     93824994540484         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e204e     93824993861710         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c10     <main+64>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e204e` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x5555556e204e`. `rip` was `0x555555562c09` and is now `0x555555562c10`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 92, line 92: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main+64>:    call   0x55555556471b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x555557f6a6b0     93825036363440         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c15     <main+69>           gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a6b0`. `rdi` was `0x5555556e204e` and is now `0x555557969b34`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0x15cfc34ebdfc656` and is now `0x7ffff7c12ac8`. `r10` was `0x7fffd183313c` and is now `0xa`. `r11` was `0x555555787bc4` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c10` and is now `0x555555562c15`. The instruction is 5 bytes long (`e8 06 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 92, line 93: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x555557f6a6b0     93825036363440         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c17     <main+71>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c15` and is now `0x555555562c17`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 92, line 94: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main+71>:    je     0x555555562d1f <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x555557f6a6b0     93825036363440         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c1d     <main+77>           gs_base 0x0                0
  r8  0x502010           5251088                eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1d`. The instruction is 6 bytes long (`0f 84 02 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 92, line 95: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x555555562c1d <main+77>:    call   0x555555563c52 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
* rcx 0x84               132                  * r11 0x555555707e80     93824994016896         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x7fffffffe070     140737488347248        r13 0x1                1                      fs     0x0                0
* rdi 0x55555796af22     93825030074146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c22     <main+82>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6000000, 0x0, 0x0, 0x0}, v2_double = {0xc6000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc6, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6000000, 0x0, 0x0, 0x0}, v2_int64 = {0xc6000000, 0x0}, uint128 = 0xc6000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x443c, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v8_half = {0x0, 0x443c, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v4_float = {0x443c0000, 0x5347, 0xde, 0x41a}, v2_double = {0x5347443c0000, 0x41a000000de}, v16_int8 = {0x0, 0x0, 0x3c, 0x44, 0x47, 0x53, 0x0, 0x0, 0xde, 0x0, 0x0, 0x0, 0x1a, 0x4, 0x0, 0x0}, v8_int16 = {0x0, 0x443c, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v4_int32 = {0x443c0000, 0x5347, 0xde, 0x41a}, v2_int64 = {0x5347443c0000, 0x41a000000de}, uint128 = 0x41a000000de00005347443c0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4420, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v8_half = {0x0, 0x4420, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_float = {0x44200000, 0x20, 0x454a4552, 0x5443}, v2_double = {0x2044200000, 0x5443454a4552}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x20, 0x0, 0x0, 0x0, 0x52, 0x45, 0x4a, 0x45, 0x43, 0x54, 0x0, 0x0}, v8_int16 = {0x0, 0x4420, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_int32 = {0x44200000, 0x20, 0x454a4552, 0x5443}, v2_int64 = {0x2044200000, 0x5443454a4552}, uint128 = 0x5443454a45520000002044200000}
```

- **What:** It calls a function that we did not write: `Make_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x55555592f0d0` and is now `0x84`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a6b0` and is now `0x7fffffffe070`. `rdi` was `0x555557969b34` and is now `0x55555796af22`. `r10` was `0xa` and is now `0x44200000443c0000`. `r11` was `0x7ffff7c12ac0` and is now `0x555555707e80`. `rip` was `0x555555562c1d` and is now `0x555555562c22`. The instruction is 5 bytes long (`e8 30 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 92, line 96: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main+82>:    call   0x555555564be9 <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x55555588814c     93824995590476         ss     0x2b               43
* rcx 0x80               128                  * r11 0x555555887fcc     93824995590092         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x5555555649f8     93824992299512         r13 0x1                1                      fs     0x0                0
* rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c27     <main+87>           gs_base 0x0                0
* r8  0x80               128                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_double = {0xc6908ffbfffff, 0x0}, v16_int8 = {0xff, 0xff, 0xbf, 0xff, 0x8, 0x69, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_int64 = {0xc6908ffbfffff, 0x0}, uint128 = 0xc6908ffbfffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x1b1b, 0xff1b, 0x4343, 0xff43, 0x4747, 0xff47, 0x4747, 0xff47}, v8_half = {0x1b1b, 0xff1b, 0x4343, 0xff43, 0x4747, 0xff47, 0x4747, 0xff47}, v4_float = {0xff1b1b1b, 0xff434343, 0xff474747, 0xff474747}, v2_double = {0xff434343ff1b1b1b, 0xff474747ff474747}, v16_int8 = {0x1b, 0x1b, 0x1b, 0xff, 0x43, 0x43, 0x43, 0xff, 0x47, 0x47, 0x47, 0xff, 0x47, 0x47, 0x47, 0xff}, v8_int16 = {0x1b1b, 0xff1b, 0x4343, 0xff43, 0x4747, 0xff47, 0x4747, 0xff47}, v4_int32 = {0xff1b1b1b, 0xff434343, 0xff474747, 0xff474747}, v2_int64 = {0xff434343ff1b1b1b, 0xff474747ff474747}, uint128 = 0xff474747ff474747ff434343ff1b1b1b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb0b, 0xff0b, 0x4343, 0xff43, 0x2f2f, 0xff2f, 0x707, 0xff07}, v8_half = {0xb0b, 0xff0b, 0x4343, 0xff43, 0x2f2f, 0xff2f, 0x707, 0xff07}, v4_float = {0xff0b0b0b, 0xff434343, 0xff2f2f2f, 0xff070707}, v2_double = {0xff434343ff0b0b0b, 0xff070707ff2f2f2f}, v16_int8 = {0xb, 0xb, 0xb, 0xff, 0x43, 0x43, 0x43, 0xff, 0x2f, 0x2f, 0x2f, 0xff, 0x7, 0x7, 0x7, 0xff}, v8_int16 = {0xb0b, 0xff0b, 0x4343, 0xff43, 0x2f2f, 0xff2f, 0x707, 0xff07}, v4_int32 = {0xff0b0b0b, 0xff434343, 0xff2f2f2f, 0xff070707}, v2_int64 = {0xff434343ff0b0b0b, 0xff070707ff2f2f2f}, uint128 = 0xff070707ff2f2f2fff434343ff0b0b0b}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v8_half = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v4_float = {0xff0b0b0b, 0xff0b0b0b, 0xff232323, 0xff232323}, v2_double = {0xff0b0b0bff0b0b0b, 0xff232323ff232323}, v16_int8 = {0xb, 0xb, 0xb, 0xff, 0xb, 0xb, 0xb, 0xff, 0x23, 0x23, 0x23, 0xff, 0x23, 0x23, 0x23, 0xff}, v8_int16 = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v4_int32 = {0xff0b0b0b, 0xff0b0b0b, 0xff232323, 0xff232323}, v2_int64 = {0xff0b0b0bff0b0b0b, 0xff232323ff232323}, uint128 = 0xff232323ff232323ff0b0b0bff0b0b0b}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x2727, 0xff27, 0x1313, 0xff13, 0x707, 0xff07, 0x707, 0xff07}, v8_half = {0x2727, 0xff27, 0x1313, 0xff13, 0x707, 0xff07, 0x707, 0xff07}, v4_float = {0xff272727, 0xff131313, 0xff070707, 0xff070707}, v2_double = {0xff131313ff272727, 0xff070707ff070707}, v16_int8 = {0x27, 0x27, 0x27, 0xff, 0x13, 0x13, 0x13, 0xff, 0x7, 0x7, 0x7, 0xff, 0x7, 0x7, 0x7, 0xff}, v8_int16 = {0x2727, 0xff27, 0x1313, 0xff13, 0x707, 0xff07, 0x707, 0xff07}, v4_int32 = {0xff272727, 0xff131313, 0xff070707, 0xff070707}, v2_int64 = {0xff131313ff272727, 0xff070707ff070707}, uint128 = 0xff070707ff070707ff131313ff272727}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x1b1b, 0xff1b, 0x2727, 0xff27, 0x2323, 0xff23, 0x1b1b, 0xff1b}, v8_half = {0x1b1b, 0xff1b, 0x2727, 0xff27, 0x2323, 0xff23, 0x1b1b, 0xff1b}, v4_float = {0xff1b1b1b, 0xff272727, 0xff232323, 0xff1b1b1b}, v2_double = {0xff272727ff1b1b1b, 0xff1b1b1bff232323}, v16_int8 = {0x1b, 0x1b, 0x1b, 0xff, 0x27, 0x27, 0x27, 0xff, 0x23, 0x23, 0x23, 0xff, 0x1b, 0x1b, 0x1b, 0xff}, v8_int16 = {0x1b1b, 0xff1b, 0x2727, 0xff27, 0x2323, 0xff23, 0x1b1b, 0xff1b}, v4_int32 = {0xff1b1b1b, 0xff272727, 0xff232323, 0xff1b1b1b}, v2_int64 = {0xff272727ff1b1b1b, 0xff1b1b1bff232323}, uint128 = 0xff1b1b1bff232323ff272727ff1b1b1b}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x2f2f, 0xff2f, 0x3737, 0xff37, 0xb0b, 0xff0b, 0x1b1b, 0xff1b}, v8_half = {0x2f2f, 0xff2f, 0x3737, 0xff37, 0xb0b, 0xff0b, 0x1b1b, 0xff1b}, v4_float = {0xff2f2f2f, 0xff373737, 0xff0b0b0b, 0xff1b1b1b}, v2_double = {0xff373737ff2f2f2f, 0xff1b1b1bff0b0b0b}, v16_int8 = {0x2f, 0x2f, 0x2f, 0xff, 0x37, 0x37, 0x37, 0xff, 0xb, 0xb, 0xb, 0xff, 0x1b, 0x1b, 0x1b, 0xff}, v8_int16 = {0x2f2f, 0xff2f, 0x3737, 0xff37, 0xb0b, 0xff0b, 0x1b1b, 0xff1b}, v4_int32 = {0xff2f2f2f, 0xff373737, 0xff0b0b0b, 0xff1b1b1b}, v2_int64 = {0xff373737ff2f2f2f, 0xff1b1b1bff0b0b0b}, uint128 = 0xff1b1b1bff0b0b0bff373737ff2f2f2f}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v8_half = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v4_float = {0xff0b0b0b, 0xff0b0b0b, 0xff232323, 0xff232323}, v2_double = {0xff0b0b0bff0b0b0b, 0xff232323ff232323}, v16_int8 = {0xb, 0xb, 0xb, 0xff, 0xb, 0xb, 0xb, 0xff, 0x23, 0x23, 0x23, 0xff, 0x23, 0x23, 0x23, 0xff}, v8_int16 = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v4_int32 = {0xff0b0b0b, 0xff0b0b0b, 0xff232323, 0xff232323}, v2_int64 = {0xff0b0b0bff0b0b0b, 0xff232323ff232323}, uint128 = 0xff232323ff232323ff0b0b0bff0b0b0b}
```

- **What:** It calls a function that we did not write: `Load_Pictures`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x80`. `rsi` was `0x7fffffffe070` and is now `0x5555555649f8`. `rdi` was `0x55555796af22` and is now `0x323041484345544f`. `r8` was `0x502010` and is now `0x80`. `r9` was `0x7ffff7c12ac8` and is now `0x5555556ad660`. `r10` was `0x44200000443c0000` and is now `0x55555588814c`. `r11` was `0x555555707e80` and is now `0x555555887fcc`. `rip` was `0x555555562c22` and is now `0x555555562c27`. The instruction is 5 bytes long (`e8 c2 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 92, line 97: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main+87>:    movups xmm0,XMMWORD PTR [rip+0x17f426]        # 0x5555556e2054
(gdb) x/16xb 0x5555556e2054
0x5555556e2054:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x5555556e205c:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x55555588814c     93824995590476         ss     0x2b               43
  rcx 0x80               128                    r11 0x555555887fcc     93824995590092         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x5555555649f8     93824992299512         r13 0x1                1                      fs     0x0                0
  rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c2e     <main+94>           gs_base 0x0                0
  r8  0x80               128                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/16xb 0x5555556e2054
0x5555556e2054:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x5555556e205c:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2054`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c2e`. The instruction is 7 bytes long (`0f 10 05 26 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2054` (`Start_Eye`): `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first. Reading does not change them.

#### Step 18 of 92, line 98: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x555555562c2e <main+94>:    movups XMMWORD PTR [rip+0x33a69f],xmm0        # 0x55555589d2d4
(gdb) x/16xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x55555589d2dc:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x55555588814c     93824995590476         ss     0x2b               43
  rcx 0x80               128                    r11 0x555555887fcc     93824995590092         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x5555555649f8     93824992299512         r13 0x1                1                      fs     0x0                0
  rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c35     <main.main_Next>    gs_base 0x0                0
  r8  0x80               128                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/16xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x55555589d2dc:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d4`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x555555562c2e` and is now `0x555555562c35`. The instruction is 7 bytes long (`0f 11 05 9f a6 33 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2d4` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first.

#### Step 19 of 92, line 100: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Next>:    call   0x555555564f35 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5b0     140737488348592        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c3a     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe610, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe610, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe610, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe610, 0x7ffff4dbe82f}, v16_int8 = {0x10, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe610, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe610, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe610, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe610}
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
- **Registers:**  `rax` was `0xc` and is now `0x1`. `rcx` was `0x80` and is now `0x2`. `rsi` was `0x5555555649f8` and is now `0x1`. `rdi` was `0x323041484345544f` and is now `0x7fffebd4d3ac`. `r8` was `0x80` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x55555588814c` and is now `0x7fffffffe5b0`. `r11` was `0x555555887fcc` and is now `0x1`. `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`e8 fb 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 92, line 101: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c3a <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5b0     140737488348592        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c3c     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c3a` and is now `0x555555562c3c`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 92, line 102: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c3c <main.main_Next+7>:    je     0x555555562d1f <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5b0     140737488348592        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c42     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c3c` and is now `0x555555562c42`. The instruction is 6 bytes long (`0f 84 dd 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 92, line 103: `mov edi, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+13>:    mov    edi,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5b0     140737488348592        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c47     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It puts the number 263 (in hex `0x107`) into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x107`. `rip` was `0x555555562c42` and is now `0x555555562c47`. The instruction is 5 bytes long (`bf 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 92, line 104: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Next+18>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c4c     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe5b0` and is now `0x5555556e2094`. `rip` was `0x555555562c47` and is now `0x555555562c4c`. The instruction is 5 bytes long (`e8 9a 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 92, line 105: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c4e     <main.main_Next+25>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c4c` and is now `0x555555562c4e`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 92, line 106: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Next+25>:    je     0x555555562c74 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c74     <main.main_Right>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c4e` and is now `0x555555562c74`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 92, line 113: `mov edi, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c74 <main.main_Right>:    mov    edi,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c79     <main.main_Right+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It puts the number 262 (in hex `0x106`) into `edi`. That fills 4 bytes. Before, `edi` held 263 (in hex `0x107`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x107` and is now `0x106`. `rip` was `0x555555562c74` and is now `0x555555562c79`. The instruction is 5 bytes long (`bf 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 92, line 114: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c79 <main.main_Right+5>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c7e     <main.main_Right+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c79` and is now `0x555555562c7e`. The instruction is 5 bytes long (`e8 68 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 92, line 115: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c7e <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c80     <main.main_Right+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c7e` and is now `0x555555562c80`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 92, line 116: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c80 <main.main_Right+12>:    je     0x555555562ca6 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562ca6     <main.main_Fly>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c80` and is now `0x555555562ca6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 92, line 123: `mov edi, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca6 <main.main_Fly>:    mov    edi,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cab     <main.main_Fly+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It puts the number 265 (in hex `0x109`) into `edi`. That fills 4 bytes. Before, `edi` held 262 (in hex `0x106`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x106` and is now `0x109`. `rip` was `0x555555562ca6` and is now `0x555555562cab`. The instruction is 5 bytes long (`bf 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 92, line 124: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562cab <main.main_Fly+5>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cb0     <main.main_Fly+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cab` and is now `0x555555562cb0`. The instruction is 5 bytes long (`e8 36 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 92, line 125: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562cb0 <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cb2     <main.main_Fly+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cb0` and is now `0x555555562cb2`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 92, line 126: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cb2 <main.main_Fly+12>:    je     0x555555562cfc <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cfc     <main.main_World>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cb2` and is now `0x555555562cfc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 92, line 138: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562cfc <main.main_World>:    call   0x555555565c60 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d01     <main.main_World+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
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

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cfc` and is now `0x555555562d01`. The instruction is 5 bytes long (`e8 5f 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 92, line 139: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562d01 <main.main_World+5>:    call   0x55555556605e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d06     <main.main_World+10>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_double = {0xfffffbff000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0xff, 0xfb, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_int64 = {0xfffffbff000c6908, 0x0}, uint128 = 0xfffffbff000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x8000000080000000, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x8000000080000000, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xd5e8, 0x3f12, 0xb3f3, 0xbf51, 0x0, 0x0, 0x7f96, 0xc393}, v8_half = {0xd5e8, 0x3f12, 0xb3f3, 0xbf51, 0x0, 0x0, 0x7f96, 0xc393}, v4_float = {0x3f12d5e8, 0xbf51b3f3, 0x0, 0xc3937f96}, v2_double = {0xbf51b3f33f12d5e8, 0xc3937f9600000000}, v16_int8 = {0xe8, 0xd5, 0x12, 0x3f, 0xf3, 0xb3, 0x51, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x96, 0x7f, 0x93, 0xc3}, v8_int16 = {0xd5e8, 0x3f12, 0xb3f3, 0xbf51, 0x0, 0x0, 0x7f96, 0xc393}, v4_int32 = {0x3f12d5e8, 0xbf51b3f3, 0x0, 0xc3937f96}, v2_int64 = {0xbf51b3f33f12d5e8, 0xc3937f9600000000}, uint128 = 0xc3937f9600000000bf51b3f33f12d5e8}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x2` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x1` and is now `0xb44`. `rdi` was `0x109` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x5555579562a0`. `rip` was `0x555555562d01` and is now `0x555555562d06`. The instruction is 5 bytes long (`e8 58 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 92, line 140: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562d06 <main.main_World+10>:    call   0x5555555666ef <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ec8     93824996105928         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd388     93824996070280         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ec8     93824996105928         r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d0b     <main.main_World+15>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x3` and is now `0x555555905ec8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905ec8`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043300`. `r8` was `0xb44` and is now `0x5555580a4be0`. `r10` was `0x5555556e2094` and is now `0x5555558fd388`. `rip` was `0x555555562d06` and is now `0x555555562d0b`. The instruction is 5 bytes long (`e8 e4 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 92, line 141: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562d0b <main.main_World+15>:    call   0x555555563dcc <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ec8     93824996105928         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd388     93824996070280         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3d8     93824996070360         ds     0x0                0
  rdx 0x555555905ec8     93824996105928         r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d10     <main.main_World+20>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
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
- **Registers:**  `rsi` was `0x0` and is now `0x555558043300`. `r11` was `0x5555579562a0` and is now `0x5555558fd3d8`. `rip` was `0x555555562d0b` and is now `0x555555562d10`. The instruction is 5 bytes long (`e8 bc 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 92, line 142: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562d10 <main.main_World+20>:    call   0x5555555660aa <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d15     <main.main_World+25>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d12, 0x2e73, 0x0, 0x0, 0x4e00, 0xffdd, 0x8100, 0xff5a}, v8_half = {0x1d12, 0x2e73, 0x0, 0x0, 0x4e00, 0xffdd, 0x8100, 0xff5a}, v4_float = {0x2e731d12, 0x0, 0xffdd4e00, 0xff5a8100}, v2_double = {0x2e731d12, 0xff5a8100ffdd4e00}, v16_int8 = {0x12, 0x1d, 0x73, 0x2e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0xdd, 0xff, 0x0, 0x81, 0x5a, 0xff}, v8_int16 = {0x1d12, 0x2e73, 0x0, 0x0, 0x4e00, 0xffdd, 0x8100, 0xff5a}, v4_int32 = {0x2e731d12, 0x0, 0xffdd4e00, 0xff5a8100}, v2_int64 = {0x2e731d12, 0xff5a8100ffdd4e00}, uint128 = 0xff5a8100ffdd4e00000000002e731d12}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47d9256f, 0x0, 0x0, 0x0}, v2_double = {0x47d9256f, 0x0}, v16_int8 = {0x6f, 0x25, 0xd9, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47d9256f, 0x0, 0x0, 0x0}, v2_int64 = {0x47d9256f, 0x0}, uint128 = 0x47d9256f}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x4d7a, 0xf97f, 0x2ffa, 0x0, 0xe181, 0xfeed, 0x37bc, 0x0}, v8_half = {0x4d7a, 0xf97f, 0x2ffa, 0x0, 0xe181, 0xfeed, 0x37bc, 0x0}, v4_float = {0xf97f4d7a, 0x2ffa, 0xfeede181, 0x37bc}, v2_double = {0x2ffaf97f4d7a, 0x37bcfeede181}, v16_int8 = {0x7a, 0x4d, 0x7f, 0xf9, 0xfa, 0x2f, 0x0, 0x0, 0x81, 0xe1, 0xed, 0xfe, 0xbc, 0x37, 0x0, 0x0}, v8_int16 = {0x4d7a, 0xf97f, 0x2ffa, 0x0, 0xe181, 0xfeed, 0x37bc, 0x0}, v4_int32 = {0xf97f4d7a, 0x2ffa, 0xfeede181, 0x37bc}, v2_int64 = {0x2ffaf97f4d7a, 0x37bcfeede181}, uint128 = 0x37bcfeede18100002ffaf97f4d7a}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x4e00, 0xffdd, 0x0, 0x0, 0x1500, 0xfffb, 0x0, 0x0}, v8_half = {0x4e00, 0xffdd, 0x0, 0x0, 0x1500, 0xfffb, 0x0, 0x0}, v4_float = {0xffdd4e00, 0x0, 0xfffb1500, 0x0}, v2_double = {0xffdd4e00, 0xfffb1500}, v16_int8 = {0x0, 0x4e, 0xdd, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x15, 0xfb, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x4e00, 0xffdd, 0x0, 0x0, 0x1500, 0xfffb, 0x0, 0x0}, v4_int32 = {0xffdd4e00, 0x0, 0xfffb1500, 0x0}, v2_int64 = {0xffdd4e00, 0xfffb1500}, uint128 = 0xfffb150000000000ffdd4e00}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47d9256f, 0x0, 0x0, 0x0}, v2_double = {0x47d9256f, 0x0}, v16_int8 = {0x6f, 0x25, 0xd9, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47d9256f, 0x0, 0x0, 0x0}, v2_int64 = {0x47d9256f, 0x0}, uint128 = 0x47d9256f}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x81d2, 0x2108, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x81d2, 0x2108, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x210881d2, 0x0, 0x0, 0x0}, v2_double = {0x210881d2, 0x0}, v16_int8 = {0xd2, 0x81, 0x8, 0x21, 0x0 <repeats 12 times>}, v8_int16 = {0x81d2, 0x2108, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x210881d2, 0x0, 0x0, 0x0}, v2_int64 = {0x210881d2, 0x0}, uint128 = 0x210881d2}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x2ffb, 0x0, 0x0, 0x0, 0x37bd, 0x0}, v8_half = {0x0, 0x0, 0x2ffb, 0x0, 0x0, 0x0, 0x37bd, 0x0}, v4_float = {0x0, 0x2ffb, 0x0, 0x37bd}, v2_double = {0x2ffb00000000, 0x37bd00000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfb, 0x2f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbd, 0x37, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x2ffb, 0x0, 0x0, 0x0, 0x37bd, 0x0}, v4_int32 = {0x0, 0x2ffb, 0x0, 0x37bd}, v2_int64 = {0x2ffb00000000, 0x37bd00000000}, uint128 = 0x37bd0000000000002ffb00000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ec8` and is now `0x3`. `rcx` was `0xff` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555905ec8` and is now `0x7ffff47a32cd`. `rsi` was `0x555558043300` and is now `0xb44`. `rdi` was `0x555558043300` and is now `0x7fffebd32010`. `r8` was `0x5555580a4be0` and is now `0xb44`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd388` and is now `0x7fffebddc1c8`. `r11` was `0x5555558fd3d8` and is now `0x5555579562a0`. `rip` was `0x555555562d10` and is now `0x555555562d15`. The instruction is 5 bytes long (`e8 95 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 92, line 143: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562d15 <main.main_World+25>:    call   0x555555564f74 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x18c12            101394               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d1a     <main.main_World+30>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5190, 0x9636, 0x3ac4, 0x3fdc, 0xae10, 0x422a, 0x6484, 0x3ffe}, v8_half = {0x5190, 0x9636, 0x3ac4, 0x3fdc, 0xae10, 0x422a, 0x6484, 0x3ffe}, v4_float = {0x96365190, 0x3fdc3ac4, 0x422aae10, 0x3ffe6484}, v2_double = {0x3fdc3ac496365190, 0x3ffe6484422aae10}, v16_int8 = {0x90, 0x51, 0x36, 0x96, 0xc4, 0x3a, 0xdc, 0x3f, 0x10, 0xae, 0x2a, 0x42, 0x84, 0x64, 0xfe, 0x3f}, v8_int16 = {0x5190, 0x9636, 0x3ac4, 0x3fdc, 0xae10, 0x422a, 0x6484, 0x3ffe}, v4_int32 = {0x96365190, 0x3fdc3ac4, 0x422aae10, 0x3ffe6484}, v2_int64 = {0x3fdc3ac496365190, 0x3ffe6484422aae10}, uint128 = 0x3ffe6484422aae103fdc3ac496365190}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xae10, 0x422a, 0x6484, 0x3ffe, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xae10, 0x422a, 0x6484, 0x3ffe, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x422aae10, 0x3ffe6484, 0x0, 0x0}, v2_double = {0x3ffe6484422aae10, 0x0}, v16_int8 = {0x10, 0xae, 0x2a, 0x42, 0x84, 0x64, 0xfe, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xae10, 0x422a, 0x6484, 0x3ffe, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x422aae10, 0x3ffe6484, 0x0, 0x0}, v2_int64 = {0x3ffe6484422aae10, 0x0}, uint128 = 0x3ffe6484422aae10}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x18c12`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562d15` and is now `0x555555562d1a`. The instruction is 5 bytes long (`e8 5a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 92, line 144: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562d1a <main.main_World+30>:    jmp    0x555555562c35 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x18c12            101394                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c35     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562d1a` and is now `0x555555562c35`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 92, line 100: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Next>:    call   0x555555564f35 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5b0     140737488348592        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c3a     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe610, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe610, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe610, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe610, 0x7ffff4dbeb48}, v16_int8 = {0x10, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe610, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe610, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe610, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe610}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x18c12` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5b0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`e8 fb 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 92, line 101: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c3a <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5b0     140737488348592        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c3c     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c3a` and is now `0x555555562c3c`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 92, line 102: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c3c <main.main_Next+7>:    je     0x555555562d1f <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5b0     140737488348592        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c42     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c3c` and is now `0x555555562c42`. The instruction is 6 bytes long (`0f 84 dd 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 92, line 103: `mov edi, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+13>:    mov    edi,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5b0     140737488348592        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c47     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It puts the number 263 (in hex `0x107`) into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x107`. `rip` was `0x555555562c42` and is now `0x555555562c47`. The instruction is 5 bytes long (`bf 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 92, line 104: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Next+18>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                    * r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c4c     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe5b0` and is now `0x5555556e2094`. `r11` was `0x1` and is now `0x2`. `rip` was `0x555555562c47` and is now `0x555555562c4c`. The instruction is 5 bytes long (`e8 9a 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 92, line 105: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c4e     <main.main_Next+25>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c4c` and is now `0x555555562c4e`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 92, line 106: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Next+25>:    je     0x555555562c74 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c74     <main.main_Right>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c4e` and is now `0x555555562c74`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 92, line 113: `mov edi, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c74 <main.main_Right>:    mov    edi,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c79     <main.main_Right+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It puts the number 262 (in hex `0x106`) into `edi`. That fills 4 bytes. Before, `edi` held 263 (in hex `0x107`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x107` and is now `0x106`. `rip` was `0x555555562c74` and is now `0x555555562c79`. The instruction is 5 bytes long (`bf 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 92, line 114: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c79 <main.main_Right+5>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c7e     <main.main_Right+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c79` and is now `0x555555562c7e`. The instruction is 5 bytes long (`e8 68 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 92, line 115: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c7e <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c80     <main.main_Right+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c7e` and is now `0x555555562c80`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 92, line 116: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c80 <main.main_Right+12>:    je     0x555555562ca6 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562ca6     <main.main_Fly>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c80` and is now `0x555555562ca6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 92, line 123: `mov edi, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca6 <main.main_Fly>:    mov    edi,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cab     <main.main_Fly+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It puts the number 265 (in hex `0x109`) into `edi`. That fills 4 bytes. Before, `edi` held 262 (in hex `0x106`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x106` and is now `0x109`. `rip` was `0x555555562ca6` and is now `0x555555562cab`. The instruction is 5 bytes long (`bf 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 92, line 124: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562cab <main.main_Fly+5>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cb0     <main.main_Fly+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cab` and is now `0x555555562cb0`. The instruction is 5 bytes long (`e8 36 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 92, line 125: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562cb0 <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cb2     <main.main_Fly+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cb0` and is now `0x555555562cb2`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 92, line 126: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cb2 <main.main_Fly+12>:    je     0x555555562cfc <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cfc     <main.main_World>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cb2` and is now `0x555555562cfc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 92, line 138: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562cfc <main.main_World>:    call   0x555555565c60 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d01     <main.main_World+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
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

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cfc` and is now `0x555555562d01`. The instruction is 5 bytes long (`e8 5f 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 92, line 139: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562d01 <main.main_World+5>:    call   0x55555556605e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d06     <main.main_World+10>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x8000000080000000, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x8000000080000000, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xd5e8, 0x3f12, 0xb3f3, 0xbf51, 0x0, 0x0, 0x7f96, 0xc393}, v8_half = {0xd5e8, 0x3f12, 0xb3f3, 0xbf51, 0x0, 0x0, 0x7f96, 0xc393}, v4_float = {0x3f12d5e8, 0xbf51b3f3, 0x0, 0xc3937f96}, v2_double = {0xbf51b3f33f12d5e8, 0xc3937f9600000000}, v16_int8 = {0xe8, 0xd5, 0x12, 0x3f, 0xf3, 0xb3, 0x51, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x96, 0x7f, 0x93, 0xc3}, v8_int16 = {0xd5e8, 0x3f12, 0xb3f3, 0xbf51, 0x0, 0x0, 0x7f96, 0xc393}, v4_int32 = {0x3f12d5e8, 0xbf51b3f3, 0x0, 0xc3937f96}, v2_int64 = {0xbf51b3f33f12d5e8, 0xc3937f9600000000}, uint128 = 0xc3937f9600000000bf51b3f33f12d5e8}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x2` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x1` and is now `0xb44`. `rdi` was `0x109` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x2` and is now `0x5555579562a0`. `rip` was `0x555555562d01` and is now `0x555555562d06`. The instruction is 5 bytes long (`e8 58 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 92, line 140: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562d06 <main.main_World+10>:    call   0x5555555666ef <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ec8     93824996105928         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd388     93824996070280         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ec8     93824996105928         r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d0b     <main.main_World+15>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x3` and is now `0x555555905ec8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905ec8`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043300`. `r8` was `0xb44` and is now `0x5555580a4be0`. `r10` was `0x5555556e2094` and is now `0x5555558fd388`. `rip` was `0x555555562d06` and is now `0x555555562d0b`. The instruction is 5 bytes long (`e8 e4 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 92, line 141: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562d0b <main.main_World+15>:    call   0x555555563dcc <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ec8     93824996105928         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd388     93824996070280         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3d8     93824996070360         ds     0x0                0
  rdx 0x555555905ec8     93824996105928         r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d10     <main.main_World+20>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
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
- **Registers:**  `rsi` was `0x0` and is now `0x555558043300`. `r11` was `0x5555579562a0` and is now `0x5555558fd3d8`. `rip` was `0x555555562d0b` and is now `0x555555562d10`. The instruction is 5 bytes long (`e8 bc 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 92, line 142: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562d10 <main.main_World+20>:    call   0x5555555660aa <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d15     <main.main_World+25>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d12, 0x2e73, 0x0, 0x0, 0x4e00, 0xffdd, 0x8100, 0xff5a}, v8_half = {0x1d12, 0x2e73, 0x0, 0x0, 0x4e00, 0xffdd, 0x8100, 0xff5a}, v4_float = {0x2e731d12, 0x0, 0xffdd4e00, 0xff5a8100}, v2_double = {0x2e731d12, 0xff5a8100ffdd4e00}, v16_int8 = {0x12, 0x1d, 0x73, 0x2e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0xdd, 0xff, 0x0, 0x81, 0x5a, 0xff}, v8_int16 = {0x1d12, 0x2e73, 0x0, 0x0, 0x4e00, 0xffdd, 0x8100, 0xff5a}, v4_int32 = {0x2e731d12, 0x0, 0xffdd4e00, 0xff5a8100}, v2_int64 = {0x2e731d12, 0xff5a8100ffdd4e00}, uint128 = 0xff5a8100ffdd4e00000000002e731d12}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47d9256f, 0x0, 0x0, 0x0}, v2_double = {0x47d9256f, 0x0}, v16_int8 = {0x6f, 0x25, 0xd9, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47d9256f, 0x0, 0x0, 0x0}, v2_int64 = {0x47d9256f, 0x0}, uint128 = 0x47d9256f}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x4d7a, 0xf97f, 0x2ffa, 0x0, 0xe181, 0xfeed, 0x37bc, 0x0}, v8_half = {0x4d7a, 0xf97f, 0x2ffa, 0x0, 0xe181, 0xfeed, 0x37bc, 0x0}, v4_float = {0xf97f4d7a, 0x2ffa, 0xfeede181, 0x37bc}, v2_double = {0x2ffaf97f4d7a, 0x37bcfeede181}, v16_int8 = {0x7a, 0x4d, 0x7f, 0xf9, 0xfa, 0x2f, 0x0, 0x0, 0x81, 0xe1, 0xed, 0xfe, 0xbc, 0x37, 0x0, 0x0}, v8_int16 = {0x4d7a, 0xf97f, 0x2ffa, 0x0, 0xe181, 0xfeed, 0x37bc, 0x0}, v4_int32 = {0xf97f4d7a, 0x2ffa, 0xfeede181, 0x37bc}, v2_int64 = {0x2ffaf97f4d7a, 0x37bcfeede181}, uint128 = 0x37bcfeede18100002ffaf97f4d7a}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47d9256f, 0x0, 0x0, 0x0}, v2_double = {0x47d9256f, 0x0}, v16_int8 = {0x6f, 0x25, 0xd9, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x256f, 0x47d9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47d9256f, 0x0, 0x0, 0x0}, v2_int64 = {0x47d9256f, 0x0}, uint128 = 0x47d9256f}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ec8` and is now `0x3`. `rcx` was `0xff` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555905ec8` and is now `0x7ffff47a32cd`. `rsi` was `0x555558043300` and is now `0xb44`. `rdi` was `0x555558043300` and is now `0x7fffebd32010`. `r8` was `0x5555580a4be0` and is now `0xb44`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd388` and is now `0x7fffebddc1c8`. `r11` was `0x5555558fd3d8` and is now `0x5555579562a0`. `rip` was `0x555555562d10` and is now `0x555555562d15`. The instruction is 5 bytes long (`e8 95 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 92, line 143: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562d15 <main.main_World+25>:    call   0x555555564f74 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x18c12            101394               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d1a     <main.main_World+30>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x83e0, 0xcbf0, 0xbc0d, 0x3ff5, 0xe002, 0xedb4, 0x216f, 0x3ff6}, v8_half = {0x83e0, 0xcbf0, 0xbc0d, 0x3ff5, 0xe002, 0xedb4, 0x216f, 0x3ff6}, v4_float = {0xcbf083e0, 0x3ff5bc0d, 0xedb4e002, 0x3ff6216f}, v2_double = {0x3ff5bc0dcbf083e0, 0x3ff6216fedb4e002}, v16_int8 = {0xe0, 0x83, 0xf0, 0xcb, 0xd, 0xbc, 0xf5, 0x3f, 0x2, 0xe0, 0xb4, 0xed, 0x6f, 0x21, 0xf6, 0x3f}, v8_int16 = {0x83e0, 0xcbf0, 0xbc0d, 0x3ff5, 0xe002, 0xedb4, 0x216f, 0x3ff6}, v4_int32 = {0xcbf083e0, 0x3ff5bc0d, 0xedb4e002, 0x3ff6216f}, v2_int64 = {0x3ff5bc0dcbf083e0, 0x3ff6216fedb4e002}, uint128 = 0x3ff6216fedb4e0023ff5bc0dcbf083e0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe002, 0xedb4, 0x216f, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe002, 0xedb4, 0x216f, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xedb4e002, 0x3ff6216f, 0x0, 0x0}, v2_double = {0x3ff6216fedb4e002, 0x0}, v16_int8 = {0x2, 0xe0, 0xb4, 0xed, 0x6f, 0x21, 0xf6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe002, 0xedb4, 0x216f, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xedb4e002, 0x3ff6216f, 0x0, 0x0}, v2_int64 = {0x3ff6216fedb4e002, 0x0}, uint128 = 0x3ff6216fedb4e002}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x720d, 0x619, 0x172a, 0xcdb1, 0xb068, 0x9720, 0x58f7, 0x1bfa}, v8_half = {0x720d, 0x619, 0x172a, 0xcdb1, 0xb068, 0x9720, 0x58f7, 0x1bfa}, v4_float = {0x619720d, 0xcdb1172a, 0x9720b068, 0x1bfa58f7}, v2_double = {0xcdb1172a0619720d, 0x1bfa58f79720b068}, v16_int8 = {0xd, 0x72, 0x19, 0x6, 0x2a, 0x17, 0xb1, 0xcd, 0x68, 0xb0, 0x20, 0x97, 0xf7, 0x58, 0xfa, 0x1b}, v8_int16 = {0x720d, 0x619, 0x172a, 0xcdb1, 0xb068, 0x9720, 0x58f7, 0x1bfa}, v4_int32 = {0x619720d, 0xcdb1172a, 0x9720b068, 0x1bfa58f7}, v2_int64 = {0xcdb1172a0619720d, 0x1bfa58f79720b068}, uint128 = 0x1bfa58f79720b068cdb1172a0619720d}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x907a, 0x6c18, 0xff4, 0x86c4, 0x435, 0xd391, 0xf216, 0x7f99}, v8_half = {0x907a, 0x6c18, 0xff4, 0x86c4, 0x435, 0xd391, 0xf216, 0x7f99}, v4_float = {0x6c18907a, 0x86c40ff4, 0xd3910435, 0x7f99f216}, v2_double = {0x86c40ff46c18907a, 0x7f99f216d3910435}, v16_int8 = {0x7a, 0x90, 0x18, 0x6c, 0xf4, 0xf, 0xc4, 0x86, 0x35, 0x4, 0x91, 0xd3, 0x16, 0xf2, 0x99, 0x7f}, v8_int16 = {0x907a, 0x6c18, 0xff4, 0x86c4, 0x435, 0xd391, 0xf216, 0x7f99}, v4_int32 = {0x6c18907a, 0x86c40ff4, 0xd3910435, 0x7f99f216}, v2_int64 = {0x86c40ff46c18907a, 0x7f99f216d3910435}, uint128 = 0x7f99f216d391043586c40ff46c18907a}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x4dbc, 0x6e9, 0xd010, 0x4bfa, 0xef4a, 0xc636, 0xe8d5, 0xe7c3}, v8_half = {0x4dbc, 0x6e9, 0xd010, 0x4bfa, 0xef4a, 0xc636, 0xe8d5, 0xe7c3}, v4_float = {0x6e94dbc, 0x4bfad010, 0xc636ef4a, 0xe7c3e8d5}, v2_double = {0x4bfad01006e94dbc, 0xe7c3e8d5c636ef4a}, v16_int8 = {0xbc, 0x4d, 0xe9, 0x6, 0x10, 0xd0, 0xfa, 0x4b, 0x4a, 0xef, 0x36, 0xc6, 0xd5, 0xe8, 0xc3, 0xe7}, v8_int16 = {0x4dbc, 0x6e9, 0xd010, 0x4bfa, 0xef4a, 0xc636, 0xe8d5, 0xe7c3}, v4_int32 = {0x6e94dbc, 0x4bfad010, 0xc636ef4a, 0xe7c3e8d5}, v2_int64 = {0x4bfad01006e94dbc, 0xe7c3e8d5c636ef4a}, uint128 = 0xe7c3e8d5c636ef4a4bfad01006e94dbc}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x18c12`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562d15` and is now `0x555555562d1a`. The instruction is 5 bytes long (`e8 5a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 92, line 144: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562d1a <main.main_World+30>:    jmp    0x555555562c35 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x18c12            101394                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c35     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562d1a` and is now `0x555555562c35`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 92, line 100: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Next>:    call   0x555555564f35 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x3                3                      ss     0x2b               43
  rcx 0x18c12            101394                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c3a     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x3`. `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`e8 fb 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 92, line 101: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c3a <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x18c12            101394                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c3c     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c3a` and is now `0x555555562c3c`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 92, line 102: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c3c <main.main_Next+7>:    je     0x555555562d1f <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x18c12            101394                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d1f     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c3c` and is now `0x555555562d1f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 92, line 146: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562d1f <main.main_Close>:    call   0x555555564f82 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562d24
(gdb) continue
[LWP 101433 exited]
[LWP 101431 exited]
[LWP 101430 exited]
[LWP 101429 exited]
[LWP 101426 exited]
[LWP 101427 exited]
[LWP 101425 exited]
[LWP 101428 exited]
[LWP 101434 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a80     93824996248192         r12 0x7fffffffe8c8     140737488349384        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d24     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe56c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe56c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe56c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe56c, 0x0}, v16_int8 = {0x6c, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe56c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe56c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe56c, 0x0}, uint128 = 0x7fffffffe56c}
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
- **Registers:**  `rcx` was `0x18c12` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a80`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x3` and is now `0x0`. `rip` was `0x555555562d1f` and is now `0x555555562d24`. The instruction is 5 bytes long (`e8 5e 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 92, line 148: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562d24 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562d26     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562d24` and is now `0x555555562d26`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 92, line 149: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562d26 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe798     0x7fffffffe798       * rip    0x555555562d2a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe798:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7a8:    0x00007fffffffe8c8    0x00000001ffffe8d8
0x7fffffffe7b8:    0x0000555555562bd0    0x00007fffffffe7f0
0x7fffffffe7c8:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe790`. The processor calculates 0x7fffffffe790 + 8 = 0x7fffffffe798 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe790` and is now `0x7fffffffe798`. `rip` was `0x555555562d26` and is now `0x555555562d2a`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 69 of 92, line 150: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562d2a <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
0x7fffffffe7d0:    0x0000000000000000    0x5321229faa5bb185
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe798` and is now `0x7fffffffe7a0`. `rip` was `0x555555562d2a` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe798`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+126
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 70 of 92, line 106: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Next+25>:    je     0x555555562c74 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c50     <main.main_Next+27>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c4e` and is now `0x555555562c50`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 92, line 107: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Next+27>:    movss  xmm0,DWORD PTR [rip+0x17f40c]        # 0x5555556e2064
(gdb) x/4xb 0x5555556e2064
0x5555556e2064:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c58     <main.main_Next+35>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2064
0x5555556e2064:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2064`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c50` and is now `0x555555562c58`. The instruction is 8 bytes long (`f3 0f 10 05 0c f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2064` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 72 of 92, line 108: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x555555562c58 <main.main_Next+35>:    mulss  xmm0,DWORD PTR [rip+0x32d398]        # 0x55555588fff8
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c60     <main.main_Next+43>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588fff8`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c58` and is now `0x555555562c60`. The instruction is 8 bytes long (`f3 0f 59 05 98 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588fff8`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 73 of 92, line 109: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Next+43>:    movss  xmm1,DWORD PTR [rip+0x33a678]        # 0x55555589d2e0
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c68     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x0c    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x420c0000, 0x0, 0x0, 0x0}, v2_double = {0x420c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x420c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x420c0000, 0x0}, uint128 = 0x420c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2e0`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 35. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c60` and is now `0x555555562c68`. The instruction is 8 bytes long (`f3 0f 10 0d 78 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d2e0`: `00 00 0c 42`. The lowest byte stands first. Reading does not change them. As a float that is 35.

#### Step 74 of 92, line 110: `addss xmm1, xmm0`

*turn to the left*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Next+51>:    addss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c6c     <main.main_Next+55>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42120000, 0x0, 0x0, 0x0}, v2_double = {0x42120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42120000, 0x0, 0x0, 0x0}, v2_int64 = {0x42120000, 0x0}, uint128 = 0x42120000}
```

- **What:** It calculates with the lowest float of each register: 35 + 1.5 = 36.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c6c`. The instruction is 4 bytes long (`f3 0f 58 c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 92, line 111: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562c6c <main.main_Next+55>:    movss  DWORD PTR [rip+0x33a66c],xmm1        # 0x55555589d2e0
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c74     <main.main_Right>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x12    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42120000, 0x0, 0x0, 0x0}, v2_double = {0x42120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42120000, 0x0, 0x0, 0x0}, v2_int64 = {0x42120000, 0x0}, uint128 = 0x42120000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2e0`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 36.5.
- **Registers:**  `rip` was `0x555555562c6c` and is now `0x555555562c74`. The instruction is 8 bytes long (`f3 0f 11 0d 6c a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2e0` were `00 00 0c 42` and are now `00 00 12 42`. The lowest byte stands first. As a float that is 36.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+176
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 76 of 92, line 116: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c80 <main.main_Right+12>:    je     0x555555562ca6 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c82     <main.main_Right+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c80` and is now `0x555555562c82`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 92, line 117: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Right+14>:    movss  xmm0,DWORD PTR [rip+0x17f3da]        # 0x5555556e2064
(gdb) x/4xb 0x5555556e2064
0x5555556e2064:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c8a     <main.main_Right+22>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2064
0x5555556e2064:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2064`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c8a`. The instruction is 8 bytes long (`f3 0f 10 05 da f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2064` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 78 of 92, line 118: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x555555562c8a <main.main_Right+22>:    mulss  xmm0,DWORD PTR [rip+0x32d366]        # 0x55555588fff8
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c92     <main.main_Right+30>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588fff8`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c8a` and is now `0x555555562c92`. The instruction is 8 bytes long (`f3 0f 59 05 66 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588fff8`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 79 of 92, line 119: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c92 <main.main_Right+30>:    movss  xmm1,DWORD PTR [rip+0x33a646]        # 0x55555589d2e0
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c9a     <main.main_Right+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x0c    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x420c0000, 0x0, 0x0, 0x0}, v2_double = {0x420c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x420c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x420c0000, 0x0}, uint128 = 0x420c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2e0`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 35. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c92` and is now `0x555555562c9a`. The instruction is 8 bytes long (`f3 0f 10 0d 46 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d2e0`: `00 00 0c 42`. The lowest byte stands first. Reading does not change them. As a float that is 35.

#### Step 80 of 92, line 120: `subss xmm1, xmm0`

*turn to the right*

```text
(gdb) x/i $rip
=> 0x555555562c9a <main.main_Right+38>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c9e     <main.main_Right+42>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42060000, 0x0, 0x0, 0x0}, v2_double = {0x42060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42060000, 0x0, 0x0, 0x0}, v2_int64 = {0x42060000, 0x0}, uint128 = 0x42060000}
```

- **What:** It calculates with the lowest float of each register: 35 − 1.5 = 33.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c9a` and is now `0x555555562c9e`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 92, line 121: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562c9e <main.main_Right+42>:    movss  DWORD PTR [rip+0x33a63a],xmm1        # 0x55555589d2e0
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562ca6     <main.main_Fly>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x06    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42060000, 0x0, 0x0, 0x0}, v2_double = {0x42060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42060000, 0x0, 0x0, 0x0}, v2_int64 = {0x42060000, 0x0}, uint128 = 0x42060000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2e0`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 33.5.
- **Registers:**  `rip` was `0x555555562c9e` and is now `0x555555562ca6`. The instruction is 8 bytes long (`f3 0f 11 0d 3a a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2e0` were `00 00 0c 42` and are now `00 00 06 42`. The lowest byte stands first. As a float that is 33.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+226
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 82 of 92, line 126: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cb2 <main.main_Fly+12>:    je     0x555555562cfc <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cb4     <main.main_Fly+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562cb2` and is now `0x555555562cb4`. The instruction is 2 bytes long (`74 48`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 92, line 127: `movss xmm2, [Fly_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x555555562cb4 <main.main_Fly+14>:    movss  xmm2,DWORD PTR [rip+0x17f3ac]        # 0x5555556e2068
(gdb) x/4xb 0x5555556e2068
0x5555556e2068:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cbc     <main.main_Fly+22>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2068
0x5555556e2068:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2068`. That is the place that we call `Fly_Speed`. It copies one float, 4 bytes, from the memory at `[Fly_Speed]` into `xmm2`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562cb4` and is now `0x555555562cbc`. The instruction is 8 bytes long (`f3 0f 10 15 ac f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2068` (`Fly_Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 84 of 92, line 128: `mulss xmm2, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x555555562cbc <main.main_Fly+22>:    mulss  xmm2,DWORD PTR [rip+0x32d334]        # 0x55555588fff8
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cc4     <main.main_Fly+30>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588fff8`. It calculates with the lowest float of each register: 200 × 0.01666667 = 3.333333. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562cbc` and is now `0x555555562cc4`. The instruction is 8 bytes long (`f3 0f 59 15 34 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588fff8`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 85 of 92, line 129: `movss xmm0, [To_Front]`

*X of the arrow*

```text
(gdb) x/i $rip
=> 0x555555562cc4 <main.main_Fly+30>:    movss  xmm0,DWORD PTR [rip+0x33a634]        # 0x55555589d300
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562ccc     <main.main_Fly+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d300`. It copies one float, 4 bytes, from the memory at `[To_Front]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562cc4` and is now `0x555555562ccc`. The instruction is 8 bytes long (`f3 0f 10 05 34 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d300`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 86 of 92, line 130: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main.main_Fly+38>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cd0     <main.main_Fly+42>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562ccc` and is now `0x555555562cd0`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 92, line 131: `addss xmm0, [Eye]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x555555562cd0 <main.main_Fly+42>:    addss  xmm0,DWORD PTR [rip+0x33a5fc]        # 0x55555589d2d4
(gdb) x/4xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cd8     <main.main_Fly+50>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x16    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d4`. It calculates with the lowest float of each register: 0 + 600 = 600. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562cd0` and is now `0x555555562cd8`. The instruction is 8 bytes long (`f3 0f 58 05 fc a5 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d2d4`: `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 88 of 92, line 132: `movss [Eye], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562cd8 <main.main_Fly+50>:    movss  DWORD PTR [rip+0x33a5f4],xmm0        # 0x55555589d2d4
(gdb) x/4xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562ce0     <main.main_Fly+58>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x16    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is 600.
- **Registers:**  `rip` was `0x555555562cd8` and is now `0x555555562ce0`. The instruction is 8 bytes long (`f3 0f 11 05 f4 a5 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x55555589d2d4`: `00 00 16 44`. The same bytes stood there before, so nothing looks different.

#### Step 89 of 92, line 133: `movss xmm0, [To_Front+4]`

*Y of the arrow*

```text
(gdb) x/i $rip
=> 0x555555562ce0 <main.main_Fly+58>:    movss  xmm0,DWORD PTR [rip+0x33a61c]        # 0x55555589d304
(gdb) x/4xb 0x55555589d304
0x55555589d304:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562ce8     <main.main_Fly+66>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d304
0x55555589d304:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d304`. It copies one float, 4 bytes, from the memory at `[To_Front+4]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562ce0` and is now `0x555555562ce8`. The instruction is 8 bytes long (`f3 0f 10 05 1c a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d304`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 90 of 92, line 134: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x555555562ce8 <main.main_Fly+66>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cec     <main.main_Fly+70>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562ce8` and is now `0x555555562cec`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 92, line 135: `addss xmm0, [Eye+4]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x555555562cec <main.main_Fly+70>:    addss  xmm0,DWORD PTR [rip+0x33a5e4]        # 0x55555589d2d8
(gdb) x/4xb 0x55555589d2d8
0x55555589d2d8:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cf4     <main.main_Fly+78>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2d8
0x55555589d2d8:    0x00    0x00    0x70    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d8`. It calculates with the lowest float of each register: 0 + 60 = 60. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562cec` and is now `0x555555562cf4`. The instruction is 8 bytes long (`f3 0f 58 05 e4 a5 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d2d8`: `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 92 of 92, line 136: `movss [Eye+4], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562cf4 <main.main_Fly+78>:    movss  DWORD PTR [rip+0x33a5dc],xmm0        # 0x55555589d2d8
(gdb) x/4xb 0x55555589d2d8
0x55555589d2d8:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8c8     140737488349384        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe840     0x7fffffffe840         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562cfc     <main.main_World>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8c8
0x7fffffffe7b0:    0x00000001ffffe8d8    0x0000555555562bd0
0x7fffffffe7c0:    0x00007fffffffe7f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2d8
0x55555589d2d8:    0x00    0x00    0x70    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is 60.
- **Registers:**  `rip` was `0x555555562cf4` and is now `0x555555562cfc`. The instruction is 8 bytes long (`f3 0f 11 05 dc a5 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x55555589d2d8`: `00 00 70 42`. The same bytes stood there before, so nothing looks different.

**This page shows the steps 63 to 100 of the 100 steps of `where`.** You find all of them in the extra book [58-floors.pdf](../textbook/steps/58-floors.pdf).

---

## More Programs

The extra book [58-floors.pdf](../textbook/steps/58-floors.pdf) shows the steps of the other programs of this chapter, too: `broken` (92), `dance` (111), `fixed` (92), `flood` (105).

[Back to Week 84](WEEK084.md)
