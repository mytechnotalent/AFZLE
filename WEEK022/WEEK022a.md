# Week 22a: Every Line and Every Step in GDB

This is the second notebook of [Week 22](WEEK022.md), *Flags: Who Changes Them and How to Read Them*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 21a](../WEEK021/WEEK021a.md) has stopped. There you also find the source code of `flags`, and the way into `gdb`.

#### Step 68 of 140, line 79: `mov ecx, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Show+14>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0xc8               200                    r11 0x0                0                      ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x64               100                    r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Show+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is 200 (in hex `0xc8`). Before, `ecx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xc8`. `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 69 of 140, line 80: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Show+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0xc8               200                    r11 0x0                0                      ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x64               100                    r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <main.main_Show+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 200 (in hex `0xc8`).
- **Registers:**  `rax` was `0xc8` and is now `0x0`. `rip` was `0x555555555188` and is now `0x55555555518a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 70 of 140, line 81: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Show+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518f     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rcx` was `0xc8` and is now `0x0`. `rdx` was `0x64` and is now `0x0`. `rsi` was `0x64` and is now `0x7fffffffe801`. `rdi` was `0x55555555801a` and is now `0x7fffffffe7d0`. `rip` was `0x55555555518a` and is now `0x55555555518f`. The instruction is 5 bytes long (`e8 a1 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 140, line 82: `lea rdi, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Show+24>:    lea    rdi,[rip+0x2e94]        # 0x55555555802a
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
* rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555196     <main.main_Show+31>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802a` goes into `rdi`. This is the address of `Text_Flags`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555802a`. `rip` was `0x55555555518f` and is now `0x555555555196`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 140, line 83: `movzx esi, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Show+31>:    movzx  esi,BYTE PTR [rip+0x2eb3]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x0                0                      r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519d     <main.main_Show+38>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It takes the small number `0` from the memory at `[Flags]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x0`. `rip` was `0x555555555196` and is now `0x55555555519d`. The instruction is 7 bytes long (`0f b6 35 b3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text_More+22`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 73 of 140, line 84: `movzx edx, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Show+38>:    movzx  edx,BYTE PTR [rip+0x2ead]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a4     <main.main_Show+45>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It takes the small number `0` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x55555555519d` and is now `0x5555555551a4`. The instruction is 7 bytes long (`0f b6 15 ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558051` (`Text_More+23`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 74 of 140, line 85: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Show+45>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a6     <main.main_Show+47>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xf` and is now `0x0`. `rip` was `0x5555555551a4` and is now `0x5555555551a6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 140, line 86: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main.main_Show+47>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <main.main_Show+52>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x0` and is now `0x7fffffffe801`. `rdi` was `0x55555555802a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551a6` and is now `0x5555555551ab`. The instruction is 5 bytes long (`e8 85 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 140, line 87: `lea rdi, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main.main_Show+52>:    lea    rdi,[rip+0x2e88]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <main.main_Show+59>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_More`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 88 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 140, line 88: `movzx esi, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main.main_Show+59>:    movzx  esi,BYTE PTR [rip+0x2e99]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x1                1                      r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b9     <main.main_Show+66>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It takes the small number `1` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x1`. `rip` was `0x5555555551b2` and is now `0x5555555551b9`. The instruction is 7 bytes long (`0f b6 35 99 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558052` (`Text_More+24`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 78 of 140, line 89: `movzx edx, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main.main_Show+66>:    movzx  edx,BYTE PTR [rip+0x2e93]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x1                1                      r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c0     <main.main_Show+73>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It takes the small number `1` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x5555555551b9` and is now `0x5555555551c0`. The instruction is 7 bytes long (`0f b6 15 93 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558053` (`Text_More+25`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 79 of 140, line 90: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <main.main_Show+73>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x1                1                      r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c2     <main.main_Show+75>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x5555555551c0` and is now `0x5555555551c2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 140, line 91: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Show+75>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main.main_Show+80>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551c2` and is now `0x5555555551c7`. The instruction is 5 bytes long (`e8 69 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 140, line 92: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Show+80>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551cb     <main.main_Show+84>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `rbx` held `0x555555558014`. The processor calculates 0x555555558014 + 2 = 0x555555558016 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558014` and is now `0x555555558016`. `rip` was `0x5555555551c7` and is now `0x5555555551cb`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 140, line 93: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Show+84>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ce     <main.main_Show+87>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x5555555551cb` and is now `0x5555555551ce`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 140, line 94: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Show+87>:    jne    0x555555555152 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555152     <main.main_Add>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Add`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551ce` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 140, line 68: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558016
0x555555558016:    0xfb
(gdb) stepi
(gdb) info registers
* rax 0xfb               251                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Add+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558016
0x555555558016:    0xfb
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558016`. That is the address: `0x555555558016`. That is the place that we call `Pairs+6`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is `0xfb` (with a sign that is -5). Before, `al` held 13 (in hex `0xd`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0xd` and is now `0xfb`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558016` (`Pairs+6`): `fb`. The lowest byte stands first. Reading does not change them.

#### Step 85 of 140, line 69: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558017
0x555555558017:    0x05
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Add+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558017
0x555555558017:    0x05
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558016`. It calculates `rbx+0x1` and gets `0x555555558017`. That is the place that we call `Pairs+7`. `al` held `0xfb` (with a sign that is -5). The memory at `[rbx+1]` holds `5`. The processor calculates -5 + 5 = 0 and puts the result into `al`.
- **Registers:**  `rax` was `0xfb` and is now `0x0`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558017` (`Pairs+7`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 86 of 140, line 70: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Add+5>:    setb   BYTE PTR [rip+0x2ef2]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Add+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is yes, so the memory at `[Flags]` becomes 1.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`0f 92 05 f2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558050` (`Text_More+22`) were `00` and are now `01`. The lowest byte stands first.

#### Step 87 of 140, line 71: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Add+12>:    sete   BYTE PTR [rip+0x2eec]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Add+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so the memory at `[Flags+1]` becomes 1.
- **Registers:**  `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`0f 94 05 ec 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558051` (`Text_More+23`) were `00` and are now `01`. The lowest byte stands first.

#### Step 88 of 140, line 72: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Add+19>:    sets   BYTE PTR [rip+0x2ee6]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Add+26>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is no, so the memory at `[Flags+2]` becomes 0.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`0f 98 05 e6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558052` (`Text_More+24`) were `01` and are now `00`. The lowest byte stands first.

#### Step 89 of 140, line 73: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Add+26>:    seto   BYTE PTR [rip+0x2ee0]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Add+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is no, so the memory at `[Flags+3]` becomes 0.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x555555555173`. The instruction is 7 bytes long (`0f 90 05 e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558053` (`Text_More+25`) were `01` and are now `00`. The lowest byte stands first.

#### Step 90 of 140, line 74: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185      * r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r13` was `0xc8` and is now `0x0`. `rip` was `0x555555555173` and is now `0x555555555177`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 140, line 76: `lea rdi, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Show>:    lea    rdi,[rip+0x2e9c]        # 0x55555555801a
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Show+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801a` goes into `rdi`. This is the address of `Text_Sum`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d 9c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 140, line 77: `movzx esi, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Show+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558016
0x555555558016:    0xfb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0xfb               251                    r13 0x0                0                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558016
0x555555558016:    0xfb
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558016`. That is the address: `0x555555558016`. That is the place that we call `Pairs+6`. It takes the small number `0xfb` (with a sign that is -5) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 251 (in hex `0xfb`).
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0xfb`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558016` (`Pairs+6`): `fb`. The lowest byte stands first. Reading does not change them.

#### Step 93 of 140, line 78: `movzx edx, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Show+10>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558017
0x555555558017:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x5                5                      r12 0x2                2                      es     0x0                0
  rsi 0xfb               251                    r13 0x0                0                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558017
0x555555558017:    0x05
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558016`. It calculates `rbx+0x1` and gets `0x555555558017`. That is the place that we call `Pairs+7`. It takes the small number `5` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `rdx` was `0x0` and is now `0x5`. `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558017` (`Pairs+7`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 94 of 140, line 79: `mov ecx, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Show+14>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x2                2                      es     0x0                0
  rsi 0xfb               251                    r13 0x0                0                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Show+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10257            [ CF PF AF ZF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 140, line 80: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Show+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x2                2                      es     0x0                0
  rsi 0xfb               251                    r13 0x0                0                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <main.main_Show+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555188` and is now `0x55555555518a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 140, line 81: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Show+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518f     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rdx` was `0x5` and is now `0x0`. `rsi` was `0xfb` and is now `0x7fffffffe801`. `rdi` was `0x55555555801a` and is now `0x7fffffffe7d0`. `rip` was `0x55555555518a` and is now `0x55555555518f`. The instruction is 5 bytes long (`e8 a1 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 140, line 82: `lea rdi, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Show+24>:    lea    rdi,[rip+0x2e94]        # 0x55555555802a
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555196     <main.main_Show+31>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802a` goes into `rdi`. This is the address of `Text_Flags`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555802a`. `rip` was `0x55555555518f` and is now `0x555555555196`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 140, line 83: `movzx esi, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Show+31>:    movzx  esi,BYTE PTR [rip+0x2eb3]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519d     <main.main_Show+38>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It takes the small number `1` from the memory at `[Flags]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x1`. `rip` was `0x555555555196` and is now `0x55555555519d`. The instruction is 7 bytes long (`0f b6 35 b3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text_More+22`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 99 of 140, line 84: `movzx edx, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Show+38>:    movzx  edx,BYTE PTR [rip+0x2ead]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x2                2                      es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a4     <main.main_Show+45>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It takes the small number `1` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x55555555519d` and is now `0x5555555551a4`. The instruction is 7 bytes long (`0f b6 15 ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558051` (`Text_More+23`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 100 of 140, line 85: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Show+45>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x2                2                      es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a6     <main.main_Show+47>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xf` and is now `0x0`. `rip` was `0x5555555551a4` and is now `0x5555555551a6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 140, line 86: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main.main_Show+47>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <main.main_Show+52>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe801`. `rdi` was `0x55555555802a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551a6` and is now `0x5555555551ab`. The instruction is 5 bytes long (`e8 85 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 102 of 140, line 87: `lea rdi, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main.main_Show+52>:    lea    rdi,[rip+0x2e88]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <main.main_Show+59>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_More`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 88 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 140, line 88: `movzx esi, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main.main_Show+59>:    movzx  esi,BYTE PTR [rip+0x2e99]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b9     <main.main_Show+66>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It takes the small number `0` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b9`. The instruction is 7 bytes long (`0f b6 35 99 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558052` (`Text_More+24`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 104 of 140, line 89: `movzx edx, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main.main_Show+66>:    movzx  edx,BYTE PTR [rip+0x2e93]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c0     <main.main_Show+73>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It takes the small number `0` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x5555555551b9` and is now `0x5555555551c0`. The instruction is 7 bytes long (`0f b6 15 93 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558053` (`Text_More+25`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 105 of 140, line 90: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <main.main_Show+73>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c2     <main.main_Show+75>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x5555555551c0` and is now `0x5555555551c2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 140, line 91: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Show+75>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main.main_Show+80>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x0` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551c2` and is now `0x5555555551c7`. The instruction is 5 bytes long (`e8 69 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 140, line 92: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Show+80>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551cb     <main.main_Show+84>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `rbx` held `0x555555558016`. The processor calculates 0x555555558016 + 2 = 0x555555558018 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558016` and is now `0x555555558018`. `rip` was `0x5555555551c7` and is now `0x5555555551cb`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 140, line 93: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Show+84>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ce     <main.main_Show+87>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x5555555551cb` and is now `0x5555555551ce`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 140, line 94: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Show+87>:    jne    0x555555555152 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555152     <main.main_Add>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Add`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551ce` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 140, line 68: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558018
0x555555558018:    0x80
(gdb) stepi
(gdb) info registers
* rax 0x80               128                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Add+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558018
0x555555558018:    0x80
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558018`. That is the address: `0x555555558018`. That is the place that we call `Pairs+8`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is `0x80` (with a sign that is -128). Before, `al` held 13 (in hex `0xd`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0xd` and is now `0x80`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Pairs+8`): `80`. The lowest byte stands first. Reading does not change them.

#### Step 111 of 140, line 69: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558019
0x555555558019:    0x80
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Add+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558019
0x555555558019:    0x80
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558018`. It calculates `rbx+0x1` and gets `0x555555558019`. That is the place that we call `Pairs+9`. `al` held `0x80` (with a sign that is -128). The memory at `[rbx+1]` holds `0x80` (with a sign that is -128). The processor calculates -128 + -128 = 0 and puts the result into `al`.
- **Registers:**  `rax` was `0x80` and is now `0x0`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 1, because with a sign the result did not fit. It was 0 before. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x555555558019` (`Pairs+9`): `80`. The lowest byte stands first. Reading does not change them.

#### Step 112 of 140, line 70: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Add+5>:    setb   BYTE PTR [rip+0x2ef2]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Add+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is yes, so the memory at `[Flags]` becomes 1.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`0f 92 05 f2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step writes to the bytes at `0x555555558050` (`Text_More+22`): `01`. The same bytes stood there before, so nothing looks different.

#### Step 113 of 140, line 71: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Add+12>:    sete   BYTE PTR [rip+0x2eec]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Add+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so the memory at `[Flags+1]` becomes 1.
- **Registers:**  `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`0f 94 05 ec 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step writes to the bytes at `0x555555558051` (`Text_More+23`): `01`. The same bytes stood there before, so nothing looks different.

#### Step 114 of 140, line 72: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Add+19>:    sets   BYTE PTR [rip+0x2ee6]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Add+26>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is no, so the memory at `[Flags+2]` becomes 0.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`0f 98 05 e6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step writes to the bytes at `0x555555558052` (`Text_More+24`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 115 of 140, line 73: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Add+26>:    seto   BYTE PTR [rip+0x2ee0]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Add+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is yes, so the memory at `[Flags+3]` becomes 1.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x555555555173`. The instruction is 7 bytes long (`0f 90 05 e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The bytes at `0x555555558053` (`Text_More+25`) were `00` and are now `01`. The lowest byte stands first.

#### Step 116 of 140, line 74: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555555173` and is now `0x555555555177`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 117 of 140, line 76: `lea rdi, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Show>:    lea    rdi,[rip+0x2e9c]        # 0x55555555801a
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Show+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801a` goes into `rdi`. This is the address of `Text_Sum`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d 9c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 118 of 140, line 77: `movzx esi, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Show+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558018
0x555555558018:    0x80
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x80               128                    r13 0x0                0                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558018
0x555555558018:    0x80
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558018`. That is the address: `0x555555558018`. That is the place that we call `Pairs+8`. It takes the small number `0x80` (with a sign that is -128) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 128 (in hex `0x80`).
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x80`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step reads the bytes at `0x555555558018` (`Pairs+8`): `80`. The lowest byte stands first. Reading does not change them.

#### Step 119 of 140, line 78: `movzx edx, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Show+10>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558019
0x555555558019:    0x80
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x80               128                    r12 0x1                1                      es     0x0                0
  rsi 0x80               128                    r13 0x0                0                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558019
0x555555558019:    0x80
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558018`. It calculates `rbx+0x1` and gets `0x555555558019`. That is the place that we call `Pairs+9`. It takes the small number `0x80` (with a sign that is -128) from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 128 (in hex `0x80`).
- **Registers:**  `rdx` was `0x0` and is now `0x80`. `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step reads the bytes at `0x555555558019` (`Pairs+9`): `80`. The lowest byte stands first. Reading does not change them.

#### Step 120 of 140, line 79: `mov ecx, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Show+14>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x80               128                    r12 0x1                1                      es     0x0                0
  rsi 0x80               128                    r13 0x0                0                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Show+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a47            [ CF PF ZF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 121 of 140, line 80: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Show+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x80               128                    r12 0x1                1                      es     0x0                0
  rsi 0x80               128                    r13 0x0                0                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <main.main_Show+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555188` and is now `0x55555555518a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 122 of 140, line 81: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Show+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518f     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rdx` was `0x80` and is now `0x0`. `rsi` was `0x80` and is now `0x7fffffffe801`. `rdi` was `0x55555555801a` and is now `0x7fffffffe7d0`. `rip` was `0x55555555518a` and is now `0x55555555518f`. The instruction is 5 bytes long (`e8 a1 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 123 of 140, line 82: `lea rdi, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Show+24>:    lea    rdi,[rip+0x2e94]        # 0x55555555802a
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555196     <main.main_Show+31>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802a` goes into `rdi`. This is the address of `Text_Flags`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555802a`. `rip` was `0x55555555518f` and is now `0x555555555196`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 140, line 83: `movzx esi, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Show+31>:    movzx  esi,BYTE PTR [rip+0x2eb3]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519d     <main.main_Show+38>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It takes the small number `1` from the memory at `[Flags]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x1`. `rip` was `0x555555555196` and is now `0x55555555519d`. The instruction is 7 bytes long (`0f b6 35 b3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text_More+22`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 125 of 140, line 84: `movzx edx, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Show+38>:    movzx  edx,BYTE PTR [rip+0x2ead]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a4     <main.main_Show+45>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It takes the small number `1` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x55555555519d` and is now `0x5555555551a4`. The instruction is 7 bytes long (`0f b6 15 ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558051` (`Text_More+23`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 126 of 140, line 85: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Show+45>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a6     <main.main_Show+47>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xf` and is now `0x0`. `rip` was `0x5555555551a4` and is now `0x5555555551a6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 140, line 86: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main.main_Show+47>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <main.main_Show+52>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe801`. `rdi` was `0x55555555802a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551a6` and is now `0x5555555551ab`. The instruction is 5 bytes long (`e8 85 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 128 of 140, line 87: `lea rdi, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main.main_Show+52>:    lea    rdi,[rip+0x2e88]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <main.main_Show+59>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_More`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 88 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 140, line 88: `movzx esi, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main.main_Show+59>:    movzx  esi,BYTE PTR [rip+0x2e99]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b9     <main.main_Show+66>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It takes the small number `0` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b9`. The instruction is 7 bytes long (`0f b6 35 99 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558052` (`Text_More+24`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 130 of 140, line 89: `movzx edx, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main.main_Show+66>:    movzx  edx,BYTE PTR [rip+0x2e93]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c0     <main.main_Show+73>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It takes the small number `1` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x5555555551b9` and is now `0x5555555551c0`. The instruction is 7 bytes long (`0f b6 15 93 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558053` (`Text_More+25`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 131 of 140, line 90: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <main.main_Show+73>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c2     <main.main_Show+75>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x5555555551c0` and is now `0x5555555551c2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 140, line 91: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Show+75>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main.main_Show+80>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551c2` and is now `0x5555555551c7`. The instruction is 5 bytes long (`e8 69 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 140, line 92: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Show+80>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x55555555801a     93824992247834         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551cb     <main.main_Show+84>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `rbx` held `0x555555558018`. The processor calculates 0x555555558018 + 2 = 0x55555555801a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558018` and is now `0x55555555801a`. `rip` was `0x5555555551c7` and is now `0x5555555551cb`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 140, line 93: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Show+84>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555555801a     93824992247834         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ce     <main.main_Show+87>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x5555555551cb` and is now `0x5555555551ce`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 140, line 94: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Show+87>:    jne    0x555555555152 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555555801a     93824992247834         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551ce` and is now `0x5555555551d0`. The instruction is 2 bytes long (`75 82`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 140, line 96: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551d0 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555801a     93824992247834         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d2     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x5555555551d0` and is now `0x5555555551d2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 140, line 97: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d2 <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555801a     93824992247834         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551d4     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `r13` was `0x0` and is now `0x1`. `rip` was `0x5555555551d2` and is now `0x5555555551d4`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 138 of 140, line 98: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d4 <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555801a     93824992247834         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d6     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0x0` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551d4` and is now `0x5555555551d6`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 139 of 140, line 99: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x5555555551d7     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x55555555801a` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x5555555551d6` and is now `0x5555555551d7`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 140 of 140, line 100: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551d7 <main.main_Pop_Registers+7>:    ret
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
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x8b69ae2579dfa823
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x5555555551d7` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 68 to 140 of the 140 steps of `flags`.** You find all of them in the extra book [17-flags.pdf](../textbook/steps/17-flags.pdf).

---

## More Programs

The extra book [17-flags.pdf](../textbook/steps/17-flags.pdf) shows the steps of the other programs of this chapter, too: `answer` (6), `broken` (5), `defeated` (15), `fixed` (5), `gaps` (5), `order` (5).

[Back to Week 22](WEEK022.md)
