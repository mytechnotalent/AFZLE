# Week 58a: Every Line and Every Step in GDB

This is the second notebook of [Week 58](WEEK058.md), *Sorting: Quicksort, the Race and Binary Search*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 57a](../WEEK057/WEEK057a.md) has stopped. There you also find the source code of `insertion`, and the way into `gdb`.

#### Step 85 of 423, line 82: `cmp r10d, 0`

*is this the front?*

```text
(gdb) x/i $rip
=> 0x555555555192 <Put_In.Put_In_Look>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555196     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r10d`, which holds `2`, with the number `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 423, line 83: `je .Put_In_Store`

*yes, put it here*

```text
(gdb) x/i $rip
=> 0x555555555196 <Put_In.Put_In_Look+4>:    je     0x5555555551ab <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555198     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 423, line 84: `mov r11d, [rdi+r10*4-4]`

*load the one before*

```text
(gdb) x/i $rip
=> 0x555555555198 <Put_In.Put_In_Look+6>:    mov    r11d,DWORD PTR [rdi+r10*4-0x4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240      * r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555519d     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558014` and `r10` holds `2`. It calculates `rdi+r10*4-0x4` and gets `0x555555558018`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rdi+r10*4-4]` into `r11d`. The number is 50 (in hex `0x32`). Before, `r11d` held `0`. That old number is gone now. The memory at `[rdi+r10*4-4]` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x0` and is now `0x32`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`46 8b 5c 97 fc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+4`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 88 of 423, line 85: `cmp r11d, eax`

*is it larger?*

```text
(gdb) x/i $rip
=> 0x55555555519d <Put_In.Put_In_Look+11>:    cmp    r11d,eax
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551a0     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds 50 (in hex `0x32`), with `eax`, which holds 80 (in hex `0x50`). Secretly it subtracts: 50 − 80 = -30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519d` and is now `0x5555555551a0`. The instruction is 3 bytes long (`41 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 423, line 86: `jle .Put_In_Store`

*no, put the number here*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <Put_In.Put_In_Look+14>:    jle    0x5555555551ab <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ab     <Put_In.Put_In_Stor…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Put_In_Store`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x5555555551a0` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 423, line 91: `mov [rdi+r10*4], eax`

*put the number down*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Put_In.Put_In_Store>:    mov    DWORD PTR [rdi+r10*4],eax
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551af     <Put_In.Put_In_Stor…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558014` and `r10` holds `2`. It calculates `rdi+r10*4` and gets `0x55555555801c`. That is the place that we call `Numbers+8`. It copies 4 bytes from `eax` into the memory at `[rdi+r10*4]`. The number is 80 (in hex `0x50`). The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551ab` and is now `0x5555555551af`. The instruction is 4 bytes long (`42 89 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x55555555801c` (`Numbers+8`): `50 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 91 of 423, line 92: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Put_In.Put_In_Store+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551af` and is now `0x5555555551c7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `c7 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 92 of 423, line 110: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Next+15>:    lea    rdi,[rip+0x2e46]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ce     <main.main_Next+22>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rip` was `0x5555555551c7` and is now `0x5555555551ce`. The instruction is 7 bytes long (`48 8d 3d 46 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 423, line 111: `mov esi, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Next+22>:    mov    esi,0x6
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d3     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `6` into `esi`. That fills 4 bytes. Before, `esi` held `2`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x6`. `rip` was `0x5555555551ce` and is now `0x5555555551d3`. The instruction is 5 bytes long (`be 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 423, line 112: `call Show_List`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d3 <main.main_Next+27>:    call   0x555555555150 <Show_List.Show_List_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555150     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551d8    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_List`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551d3` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `d8 51 55 55 55 55 00 00`. As a number that is `0x5555555551d8`.

#### Step 95 of 423, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <Show_List.Show_List_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555151     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555150` and is now `0x555555555151`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 96 of 423, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555151 <Show_List.Show_List_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555153     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551d8    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a0` becomes `0x7fffffffe998`. Then the number `0x7fffffffeae8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555151` and is now `0x555555555153`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `e8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeae8`.

#### Step 97 of 423, line 48: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show_List.Show_List_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 98 of 423, line 49: `mov rbx, rdi`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show_List.Show_List_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558014     93824992247828         r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555158     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558014`. Before, `rbx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558014`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 423, line 50: `mov r12d, esi`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555158 <Show_List.Show_List_Push_Registers+8>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x6                6                      es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515b     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is `6`. Before, `r12d` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeae8` and is now `0x6`. `rip` was `0x555555555158` and is now `0x55555555515b`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 423, line 51: `mov r13d, 0`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show_List.Show_List_Push_Registers+11>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
  rsi 0x6                6                    * r13 0x0                0                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `1`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x555555555161`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
  rsi 0x6                6                      r13 0x0                0                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x555555558014` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
* rsi 0x14               20                     r13 0x0                0                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `0`. It calculates `rbx+r13*4` and gets `0x555555558014`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 20 (in hex `0x14`). Before, `esi` held `6`. That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x6` and is now `0x14`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Numbers`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 103 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x32               50                     ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
  rsi 0x14               20                     r13 0x0                0                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 80 (in hex `0x50`).
- **Registers:**  `rax` was `0x50` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828       * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x7ffff7e14750` and is now `0x0`. `rdx` was `0x7ffff7e14750` and is now `0x0`. `rsi` was `0x14` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r10` was `0x2` and is now `0x1`. `r11` was `0x32` and is now `0x0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 105 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `1`, with `r12d`, which holds `6`. Secretly it subtracts: 1 − 6 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `1`. It calculates `rbx+r13*4` and gets `0x555555558018`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 50 (in hex `0x32`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x32`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+4`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 110 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x32` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 112 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with `r12d`, which holds `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x2                2                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x50               80                     r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `2`. It calculates `rbx+r13*4` and gets `0x55555555801c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 80 (in hex `0x50`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x50`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 117 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x50               80                     r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x2                2                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x50` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 119 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `3`, with `r12d`, which holds `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x3                3                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558020
0x555555558020:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0xa                10                     r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558020
0x555555558020:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `3`. It calculates `rbx+r13*4` and gets `0x555555558020`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 10 (in hex `0xa`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0xa`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 124 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0xa                10                     r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x3                3                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xa` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 126 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `4`, with `r12d`, which holds `6`. Secretly it subtracts: 4 − 6 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x4                4                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558024
0x555555558024:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x3c               60                     r13 0x4                4                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558024
0x555555558024:    0x3c    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `4`. It calculates `rbx+r13*4` and gets `0x555555558024`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 60 (in hex `0x3c`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x3c`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558024` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 131 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x3c               60                     r13 0x4                4                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x4                4                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x3c` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r13` was `0x4` and is now `0x5`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `5`, with `r12d`, which holds `6`. Secretly it subtracts: 5 − 6 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x5                5                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x1e               30                     r13 0x5                5                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558028
0x555555558028:    0x1e    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `5`. It calculates `rbx+r13*4` and gets `0x555555558028`. That is the place that we call `Numbers+20`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 30 (in hex `0x1e`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x1e`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Numbers+20`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 138 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x1e               30                     r13 0x5                5                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x5                5                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x1e` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 140 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `r13` was `0x5` and is now `0x6`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `6`, with `r12d`, which holds `6`. Secretly it subtracts: 6 − 6 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517b     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`7c e6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 423, line 60: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555517b <Show_List.Show_List_Next+26>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x6                6                      fs     0x0                0
* rdi 0xa                10                     r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555180     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7b0` (with a sign that is -6224). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0xa`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 423, line 61: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x555555555180 <Show_List.Show_List_Next+31>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555185
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
* rsi 0x555555559036     93824992251958         r13 0x6                6                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555185     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe7e1` and is now `0x555555559036`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 ab fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 145 of 423, line 63: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555185 <Show_List.Show_List_Pop_Registers>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
  rsi 0x555555559036     93824992251958       * r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555187     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551d8    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe990` becomes `0x7fffffffe998`.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `r13` was `0x6` and is now `0x1`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe990`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 146 of 423, line 64: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555187 <Show_List.Show_List_Pop_Registers+2>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559036     93824992251958         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555189     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeae8`. Then `rsp` becomes 8 larger: `0x7fffffffe998` becomes `0x7fffffffe9a0`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `r12` was `0x6` and is now `0x7fffffffeae8`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `e8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 147 of 423, line 65: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555189 <Show_List.Show_List_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559036     93824992251958         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555518a     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551d8    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbx` was `0x555555558014` and is now `0x0`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555189` and is now `0x55555555518a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 148 of 423, line 66: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555518a <Show_List.Show_List_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559036     93824992251958         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d8     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555518a` and is now `0x5555555551d8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `d8 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 149 of 423, line 113: `inc r14d`

*go to the next card*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Next+32>:    inc    r14d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559036     93824992251958         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680      * r14 0x3                3                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551db     <main.main_Next+35>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r14d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r14` was `0x2` and is now `0x3`. `rip` was `0x5555555551d8` and is now `0x5555555551db`. The instruction is 3 bytes long (`41 ff c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 423, line 114: `cmp r14d, 6`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551db <main.main_Next+35>:    cmp    r14d,0x6
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559036     93824992251958         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x3                3                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551df     <main.main_Next+39>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r14d`, which holds `3`, with the number `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551db` and is now `0x5555555551df`. The instruction is 4 bytes long (`41 83 fe 06`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `quick.asm`: the source code

```nasm
;
; FILE: quick.asm
;
; DESCRIPTION:
; Sorts by splitting the list again and again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 20, 80, 10, 60, 30                              ; six numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows all numbers of a list in one line.
;
; @details It ends the line, too.
;
; @param   rdi  address of the list
; @param   esi  how many numbers
; @retval  None
;
Show_List:
.Show_List_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rdi                                            ; keep the address
  mov       r12d, esi                                           ; keep the count
  mov       r13d, 0                                             ; begin with number 0
.Show_List_Next:
  lea       rdi, [Form]                                         ; load address of the line
  mov       esi, [rbx+r13*4]                                    ; load one number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       r13d                                                ; go to the next one
  cmp       r13d, r12d                                          ; compare with the count
  jl        .Show_List_Next                                     ; repeat for all
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
.Show_List_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sorts a part of a list.
;
; @details Small numbers go to the left, then both sides are sorted alone.
;
; @param   rdi  address of the list
; @param   esi  first index
; @param   edx  last index
; @retval  None
;
Quick_Sort:
.Quick_Sort_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, rdi                                            ; keep address of the list
  mov       r12d, esi                                           ; keep the first index
  mov       r13d, edx                                           ; keep the last index
  cmp       r12d, r13d                                          ; is there only one number?
  jge       .Quick_Sort_Pop_Registers                           ; yes, it is sorted
.Quick_Sort_Split:
  mov       eax, [rbx+r13*4]                                    ; the last number is the judge
  mov       r10d, r12d                                          ; the next small one goes here
  mov       r11d, r12d                                          ; begin with the first number
.Quick_Sort_Look:
  mov       ecx, [rbx+r11*4]                                    ; load one number
  cmp       ecx, eax                                            ; is it smaller than the judge?
  jge       .Quick_Sort_Skip                                    ; no, it may stay
  mov       edx, [rbx+r10*4]                                    ; load the one in front
  mov       [rbx+r10*4], ecx                                    ; put the small one there
  mov       [rbx+r11*4], edx                                    ; put the other one here
  inc       r10d                                                ; one small number more
.Quick_Sort_Skip:
  inc       r11d                                                ; go to the next number
  cmp       r11d, r13d                                          ; compare with the last index
  jl        .Quick_Sort_Look                                    ; repeat for all
  mov       edx, [rbx+r10*4]                                    ; load the first large one
  mov       [rbx+r10*4], eax                                    ; the judge goes between both
  mov       [rbx+r13*4], edx                                    ; the large one goes to the end
.Quick_Sort_Sides:
  mov       r14d, r10d                                          ; keep the place of the judge
  mov       rdi, rbx                                            ; load address of the list
  mov       esi, r12d                                           ; load the first index
  lea       edx, [r14-1]                                        ; it ends before the judge
  call      Quick_Sort                                          ; sort the left side
  mov       rdi, rbx                                            ; load address of the list
  lea       esi, [r14+1]                                        ; it begins behind the judge
  mov       edx, r13d                                           ; load the last index
  call      Quick_Sort                                          ; sort the right side
.Quick_Sort_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sorts six numbers.
;
; @details The function calls itself for both sides.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 6                                              ; load the count
  call      Show_List                                           ; show it
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 0                                              ; first index
  mov       edx, 5                                              ; last index
  call      Quick_Sort                                          ; sort everything
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 6                                              ; load the count
  call      Show_List                                           ; show it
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 25       | `db "%d ", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 26       | `Numbers:`                                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 27       | `dd 50, 20, 80, 10, 60, 30`                               | It writes 6 numbers into memory. `dd` means 4 bytes for each number. |
| 33       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `Show_List:`                                              | The function `Show_List` begins here. What it does: Shows all numbers of a list in one line. |
| 45       | `.Show_List_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Push_Registers`. |
| 46       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 50       | `mov r12d, esi`                                           | It copies the number in `esi` into `r12d`. `esi` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 51       | `mov r13d, 0`                                             | It puts the number 0 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 52       | `.Show_List_Next:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Next`. |
| 53       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov esi, [rbx+r13*4]`                                    | It goes to the memory at the address in `rbx` plus `r13` times 4, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 55       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 57       | `inc r13d`                                                | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 58       | `cmp r13d, r12d`                                          | It compares the number in `r13d` (4 bytes) with the number in `r12d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 59       | `jl .Show_List_Next`                                      | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Show_List_Next`. If no, it simply goes on with the next line. |
| 60       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 61       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 62       | `.Show_List_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Pop_Registers`. |
| 63       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 64       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 78       | `Quick_Sort:`                                             | The function `Quick_Sort` begins here. What it does: Sorts a part of a list. |
| 79       | `.Quick_Sort_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Push_Registers`. |
| 80       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 81       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 82       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 83       | `push r14`                                                | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 85       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 86       | `mov r12d, esi`                                           | It copies the number in `esi` into `r12d`. `esi` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 87       | `mov r13d, edx`                                           | It copies the number in `edx` into `r13d`. `edx` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 88       | `cmp r12d, r13d`                                          | It compares the number in `r12d` (4 bytes) with the number in `r13d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 89       | `jge .Quick_Sort_Pop_Registers`                           | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Quick_Sort_Pop_Registers`. If no, it simply goes on with the next line. |
| 90       | `.Quick_Sort_Split:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Split`. |
| 91       | `mov eax, [rbx+r13*4]`                                    | It goes to the memory at the address in `rbx` plus `r13` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 92       | `mov r10d, r12d`                                          | It copies the number in `r12d` into `r10d`. `r12d` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 93       | `mov r11d, r12d`                                          | It copies the number in `r12d` into `r11d`. `r12d` keeps its number, the old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 94       | `.Quick_Sort_Look:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Look`. |
| 95       | `mov ecx, [rbx+r11*4]`                                    | It goes to the memory at the address in `rbx` plus `r11` times 4, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 96       | `cmp ecx, eax`                                            | It compares the number in `ecx` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 97       | `jge .Quick_Sort_Skip`                                    | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Quick_Sort_Skip`. If no, it simply goes on with the next line. |
| 98       | `mov edx, [rbx+r10*4]`                                    | It goes to the memory at the address in `rbx` plus `r10` times 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 99       | `mov [rbx+r10*4], ecx`                                    | It copies the number in `ecx` into the memory at the address in `rbx` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 100      | `mov [rbx+r11*4], edx`                                    | It copies the number in `edx` into the memory at the address in `rbx` plus `r11` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 101      | `inc r10d`                                                | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 102      | `.Quick_Sort_Skip:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Skip`. |
| 103      | `inc r11d`                                                | It adds 1 to `r11d` (4 bytes). Writing to `r11d` sets the upper half of `r11` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 104      | `cmp r11d, r13d`                                          | It compares the number in `r11d` (4 bytes) with the number in `r13d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 105      | `jl .Quick_Sort_Look`                                     | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Quick_Sort_Look`. If no, it simply goes on with the next line. |
| 106      | `mov edx, [rbx+r10*4]`                                    | It goes to the memory at the address in `rbx` plus `r10` times 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 107      | `mov [rbx+r10*4], eax`                                    | It copies the number in `eax` into the memory at the address in `rbx` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 108      | `mov [rbx+r13*4], edx`                                    | It copies the number in `edx` into the memory at the address in `rbx` plus `r13` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 109      | `.Quick_Sort_Sides:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Sides`. |
| 110      | `mov r14d, r10d`                                          | It copies the number in `r10d` into `r14d`. `r10d` keeps its number, the old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 111      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 112      | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 113      | `lea edx, [r14-1]`                                        | It works out the address in `r14` minus 1 and puts this address into `edx`. It only calculates: it does not read the memory. No flag changes. |
| 114      | `call Quick_Sort`                                         | It calls the function `Quick_Sort`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Quick_Sort`. When `Quick_Sort` is done, its `ret` comes back to the next line. What `Quick_Sort` does: Sorts a part of a list. |
| 115      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 116      | `lea esi, [r14+1]`                                        | It works out the address in `r14` plus 1 and puts this address into `esi`. It only calculates: it does not read the memory. No flag changes. |
| 117      | `mov edx, r13d`                                           | It copies the number in `r13d` into `edx`. `r13d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 118      | `call Quick_Sort`                                         | It calls the function `Quick_Sort`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Quick_Sort`. When `Quick_Sort` is done, its `ret` comes back to the next line. What `Quick_Sort` does: Sorts a part of a list. |
| 119      | `.Quick_Sort_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Pop_Registers`. |
| 120      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 121      | `pop r14`                                                 | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 122      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 123      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 124      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 125      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 135      | `main:`                                                   | The function `main` begins here. What it does: Sorts six numbers. |
| 136      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 137      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 138      | `lea rdi, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 139      | `mov esi, 6`                                              | It puts the number 6 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 140      | `call Show_List`                                          | It calls the function `Show_List`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_List`. When `Show_List` is done, its `ret` comes back to the next line. What `Show_List` does: Shows all numbers of a list in one line. |
| 141      | `lea rdi, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 142      | `mov esi, 0`                                              | It puts the number 0 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 143      | `mov edx, 5`                                              | It puts the number 5 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 144      | `call Quick_Sort`                                         | It calls the function `Quick_Sort`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Quick_Sort`. When `Quick_Sort` is done, its `ret` comes back to the next line. What `Quick_Sort` does: Sorts a part of a list. |
| 145      | `lea rdi, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 146      | `mov esi, 6`                                              | It puts the number 6 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 147      | `call Show_List`                                          | It calls the function `Show_List`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_List`. When `Show_List` is done, its `ret` comes back to the next line. What `Show_List` does: Shows all numbers of a list in one line. |
| 148      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 149      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 150      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 151      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 157      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `quick` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK058
$ nasm -f elf64 quick.asm
$ gcc quick.o -o quick
$ gdb -q ./quick
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555206 in main ()
(gdb) x/i $rip
=> 0x555555555206 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 58 quick
```

#### Step 1 of 400, line 137: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555206 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520a     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555206` and is now `0x55555555520a`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 400, line 138: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555520a <main+4>:    lea    rdi,[rip+0x2e03]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555211     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558014`. `rip` was `0x55555555520a` and is now `0x555555555211`. The instruction is 7 bytes long (`48 8d 3d 03 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 400, line 139: `mov esi, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x555555555211 <main+11>:    mov    esi,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555216     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `6` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x6`. `rip` was `0x555555555211` and is now `0x555555555216`. The instruction is 5 bytes long (`be 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 400, line 140: `call Show_List`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555216 <main+16>:    call   0x555555555150 <Show_List.Show_List_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555150     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555206    0x00007fffffffea30
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555521b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_List`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555216` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `1b 52 55 55 55 55 00 00`. As a number that is `0x55555555521b`.

#### Step 5 of 400, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <Show_List.Show_List_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555151     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555150` and is now `0x555555555151`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 6 of 400, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555151 <Show_List.Show_List_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555153     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x000055555555521b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555151` and is now `0x555555555153`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 7 of 400, line 48: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show_List.Show_List_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555155     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 8 of 400, line 49: `mov rbx, rdi`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show_List.Show_List_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555158     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558014`. Before, `rbx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558014`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 400, line 50: `mov r12d, esi`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555158 <Show_List.Show_List_Push_Registers+8>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x6                6                      es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515b     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is `6`. Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x6`. `rip` was `0x555555555158` and is now `0x55555555515b`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 400, line 51: `mov r13d, 0`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show_List.Show_List_Push_Registers+11>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x6                6                      es     0x0                0
  rsi 0x6                6                    * r13 0x0                0                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `1`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x555555555161`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 400, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x6                6                      es     0x0                0
  rsi 0x6                6                      r13 0x0                0                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x555555558014` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 400, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x6                6                      es     0x0                0
* rsi 0x32               50                     r13 0x0                0                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `0`. It calculates `rbx+r13*4` and gets `0x555555558014`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 50 (in hex `0x32`). Before, `esi` held `6`. That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x6` and is now `0x32`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 13 of 400, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x6                6                      es     0x0                0
  rsi 0x32               50                     r13 0x0                0                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 400, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7f0     140737488349168        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
* r8  0x3                3                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x32` and is now `0x7fffffffe7f0`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `r8` was `0x7ffff7e12680` and is now `0x3`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 400, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 400, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `1`, with `r12d`, which holds `6`. Secretly it subtracts: 1 − 6 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 400, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 400, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 400, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558018
0x555555558018:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `1`. It calculates `rbx+r13*4` and gets `0x555555558018`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 20 (in hex `0x14`). Before, `esi` held `0xffffe7f0` (with a sign that is -6160). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f0` and is now `0x14`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 20 of 400, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 400, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x14` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `r8` was `0x3` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 400, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169      * r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 400, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with `r12d`, which holds `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 400, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 400, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x2                2                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 400, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x50               80                     r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `2`. It calculates `rbx+r13*4` and gets `0x55555555801c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 80 (in hex `0x50`). Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x50`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 27 of 400, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x50               80                     r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 400, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x2                2                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x50` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 400, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169      * r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 400, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `3`, with `r12d`, which holds `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 400, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 400, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x3                3                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 400, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558020
0x555555558020:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0xa                10                     r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558020
0x555555558020:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `3`. It calculates `rbx+r13*4` and gets `0x555555558020`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 10 (in hex `0xa`). Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0xa`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 34 of 400, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0xa                10                     r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 400, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x3                3                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xa` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 400, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169      * r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 400, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `4`, with `r12d`, which holds `6`. Secretly it subtracts: 4 − 6 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 400, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 400, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x4                4                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 400, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558024
0x555555558024:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x3c               60                     r13 0x4                4                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558024
0x555555558024:    0x3c    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `4`. It calculates `rbx+r13*4` and gets `0x555555558024`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 60 (in hex `0x3c`). Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x3c`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558024` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 41 of 400, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x3c               60                     r13 0x4                4                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 400, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x4                4                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x3c` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 400, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169      * r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r13` was `0x4` and is now `0x5`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 400, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `5`, with `r12d`, which holds `6`. Secretly it subtracts: 5 − 6 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 400, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 400, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x5                5                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 400, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x1e               30                     r13 0x5                5                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558028
0x555555558028:    0x1e    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `5`. It calculates `rbx+r13*4` and gets `0x555555558028`. That is the place that we call `Numbers+20`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 30 (in hex `0x1e`). Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x1e`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Numbers+20`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 48 of 400, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x1e               30                     r13 0x5                5                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 400, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x5                5                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x1e` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 400, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169      * r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `r13` was `0x5` and is now `0x6`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 400, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `6`, with `r12d`, which holds `6`. Secretly it subtracts: 6 − 6 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 400, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517b     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`7c e6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 400, line 60: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555517b <Show_List.Show_List_Next+26>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x6                6                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7c0` (with a sign that is -6208). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0xa`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 400, line 61: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x555555555180 <Show_List.Show_List_Next+31>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555185
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
* rsi 0x555555559023     93824992251939         r13 0x6                6                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555185     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe7f1` and is now `0x555555559023`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 ab fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 400, line 63: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555185 <Show_List.Show_List_Pop_Registers>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
  rsi 0x555555559023     93824992251939       * r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555187     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x000055555555521b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `r13` was `0x6` and is now `0x1`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 400, line 64: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555187 <Show_List.Show_List_Pop_Registers+2>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x6` and is now `0x7fffffffeaf8`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 57 of 400, line 65: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555189 <Show_List.Show_List_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555518a     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555206    0x00007fffffffea30
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x555555558014` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555189` and is now `0x55555555518a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 58 of 400, line 66: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555518a <Show_List.Show_List_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555521b     <main+21>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555521b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555518a` and is now `0x55555555521b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `1b 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 400, line 141: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555521b <main+21>:    lea    rdi,[rip+0x2df2]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555222     <main+28>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x555555558014`. `rip` was `0x55555555521b` and is now `0x555555555222`. The instruction is 7 bytes long (`48 8d 3d f2 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 400, line 142: `mov esi, 0`

*first index*

```text
(gdb) x/i $rip
=> 0x555555555222 <main+28>:    mov    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555227     <main+33>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `0` into `esi`. That fills 4 bytes. Before, `esi` held `0x55559023`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555555559023` and is now `0x0`. `rip` was `0x555555555222` and is now `0x555555555227`. The instruction is 5 bytes long (`be 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 400, line 143: `mov edx, 5`

*last index*

```text
(gdb) x/i $rip
=> 0x555555555227 <main+33>:    mov    edx,0x5
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555522c     <main+38>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `5` into `edx`. That fills 4 bytes. Before, `edx` held `0xf7e14750`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff7e14750` and is now `0x5`. `rip` was `0x555555555227` and is now `0x55555555522c`. The instruction is 5 bytes long (`ba 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 400, line 144: `call Quick_Sort`

*sort everything*

```text
(gdb) x/i $rip
=> 0x55555555522c <main+38>:    call   0x55555555518b <Quick_Sort.Quick_Sort_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555518b     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555231    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555206    0x00007fffffffea30
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555231`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Quick_Sort`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555522c` and is now `0x55555555518b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `31 52 55 55 55 55 00 00`. As a number that is `0x555555555231`.

#### Step 63 of 400, line 80: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555518b <Quick_Sort.Quick_Sort_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518c     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555206
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555518b` and is now `0x55555555518c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 64 of 400, line 81: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555518c <Quick_Sort.Quick_Sort_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555518e     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555231    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555518c` and is now `0x55555555518e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 65 of 400, line 82: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555518e <Quick_Sort.Quick_Sort_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555190     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x55555555518e` and is now `0x555555555190`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 66 of 400, line 83: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555190 <Quick_Sort.Quick_Sort_Push_Registers+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555192     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555231    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a0` becomes `0x7fffffffe998`. Then the number `0x7ffff7ffd000` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555190` and is now `0x555555555192`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `00 d0 ff f7 ff 7f 00 00`. As a number that is `0x7ffff7ffd000`.

#### Step 67 of 400, line 84: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555192 <Quick_Sort.Quick_Sort_Push_Registers+7>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555196     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 68 of 400, line 85: `mov rbx, rdi`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x555555555196 <Quick_Sort.Quick_Sort_Push_Registers+11>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555199     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558014`. Before, `rbx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558014`. `rip` was `0x555555555196` and is now `0x555555555199`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 400, line 86: `mov r12d, esi`

*keep the first index*

```text
(gdb) x/i $rip
=> 0x555555555199 <Quick_Sort.Quick_Sort_Push_Registers+14>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                    * r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519c     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is `0`. Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x0`. `rip` was `0x555555555199` and is now `0x55555555519c`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 400, line 87: `mov r13d, edx`

*keep the last index*

```text
(gdb) x/i $rip
=> 0x55555555519c <Quick_Sort.Quick_Sort_Push_Registers+17>:    mov    r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                    * r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519f     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r13d`. The number is `5`. Before, `r13d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x5`. `rip` was `0x55555555519c` and is now `0x55555555519f`. The instruction is 3 bytes long (`41 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 400, line 88: `cmp r12d, r13d`

*is there only one number?*

```text
(gdb) x/i $rip
=> 0x55555555519f <Quick_Sort.Quick_Sort_Push_Registers+20>:    cmp    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a2     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r12d`, which holds `0`, with `r13d`, which holds `5`. Secretly it subtracts: 0 − 5 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551a2`. The instruction is 3 bytes long (`45 39 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 400, line 89: `jge .Quick_Sort_Pop_Registers`

*yes, it is sorted*

```text
(gdb) x/i $rip
=> 0x5555555551a2 <Quick_Sort.Quick_Sort_Push_Registers+23>:    jge    0x5555555551fa <Quick_Sort.Quick_Sort_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a4     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551a2` and is now `0x5555555551a4`. The instruction is 2 bytes long (`7d 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 400, line 91: `mov eax, [rbx+r13*4]`

*the last number is the judge*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <Quick_Sort.Quick_Sort_Split>:    mov    eax,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a8     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x555555558028
0x555555558028:    0x1e    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `5`. It calculates `rbx+r13*4` and gets `0x555555558028`. That is the place that we call `Numbers+20`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `eax`. The number is 30 (in hex `0x1e`). Before, `eax` held 10 (in hex `0xa`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xa` and is now `0x1e`. `rip` was `0x5555555551a4` and is now `0x5555555551a8`. The instruction is 4 bytes long (`42 8b 04 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Numbers+20`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 74 of 400, line 92: `mov r10d, r12d`

*the next small one goes here*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Quick_Sort.Quick_Sort_Split+4>:    mov    r10d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828       * r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ab     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r10d`. The number is `0`. Before, `r10d` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`45 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 400, line 93: `mov r11d, r12d`

*begin with the first number*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Quick_Sort.Quick_Sort_Split+7>:    mov    r11d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ae     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r11d`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551ab` and is now `0x5555555551ae`. The instruction is 3 bytes long (`45 89 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 400, line 95: `mov ecx, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Quick_Sort.Quick_Sort_Look>:    mov    ecx,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
* rcx 0x32               50                     r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b2     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r11` holds `0`. It calculates `rbx+r11*4` and gets `0x555555558014`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `ecx`. The number is 50 (in hex `0x32`). Before, `ecx` held `0xf7e14750`. That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ffff7e14750` and is now `0x32`. `rip` was `0x5555555551ae` and is now `0x5555555551b2`. The instruction is 4 bytes long (`42 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 77 of 400, line 96: `cmp ecx, eax`

*is it smaller than the judge?*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Quick_Sort.Quick_Sort_Look+4>:    cmp    ecx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                     r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b4     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds 50 (in hex `0x32`), with `eax`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 50 − 30 = 20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551b2` and is now `0x5555555551b4`. The instruction is 2 bytes long (`39 c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 400, line 97: `jge .Quick_Sort_Skip`

*no, it may stay*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <Quick_Sort.Quick_Sort_Look+6>:    jge    0x5555555551c5 <Quick_Sort.Quick_Sort_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                     r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c5     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x5555555551b4` and is now `0x5555555551c5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 400, line 103: `inc r11d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Quick_Sort.Quick_Sort_Skip>:    inc    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                   * r11 0x1                1                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c8     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r11d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r11` was `0x0` and is now `0x1`. `rip` was `0x5555555551c5` and is now `0x5555555551c8`. The instruction is 3 bytes long (`41 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 400, line 104: `cmp r11d, r13d`

*compare with the last index*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <Quick_Sort.Quick_Sort_Skip+3>:    cmp    r11d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                     r11 0x1                1                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551cb     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds `1`, with `r13d`, which holds `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`45 39 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 400, line 105: `jl .Quick_Sort_Look`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551cb <Quick_Sort.Quick_Sort_Skip+6>:    jl     0x5555555551ae <Quick_Sort.Quick_Sort_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                     r11 0x1                1                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ae     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551cb` and is now `0x5555555551ae`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 400, line 95: `mov ecx, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Quick_Sort.Quick_Sort_Look>:    mov    ecx,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
* rcx 0x14               20                     r11 0x1                1                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b2     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x555555558018
0x555555558018:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r11` holds `1`. It calculates `rbx+r11*4` and gets `0x555555558018`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `ecx`. The number is 20 (in hex `0x14`). Before, `ecx` held 50 (in hex `0x32`). That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x32` and is now `0x14`. `rip` was `0x5555555551ae` and is now `0x5555555551b2`. The instruction is 4 bytes long (`42 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 83 of 400, line 96: `cmp ecx, eax`

*is it smaller than the judge?*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Quick_Sort.Quick_Sort_Look+4>:    cmp    ecx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x14               20                     r11 0x1                1                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b4     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds 20 (in hex `0x14`), with `eax`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 20 − 30 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551b2` and is now `0x5555555551b4`. The instruction is 2 bytes long (`39 c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 400, line 97: `jge .Quick_Sort_Skip`

*no, it may stay*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <Quick_Sort.Quick_Sort_Look+6>:    jge    0x5555555551c5 <Quick_Sort.Quick_Sort_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x14               20                     r11 0x1                1                      ds     0x0                0
  rdx 0x5                5                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b6     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551b4` and is now `0x5555555551b6`. The instruction is 2 bytes long (`7d 0f`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 400, line 98: `mov edx, [rbx+r10*4]`

*load the one in front*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <Quick_Sort.Quick_Sort_Look+8>:    mov    edx,DWORD PTR [rbx+r10*4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x14               20                     r11 0x1                1                      ds     0x0                0
* rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ba     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r10` holds `0`. It calculates `rbx+r10*4` and gets `0x555555558014`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r10*4]` into `edx`. The number is 50 (in hex `0x32`). Before, `edx` held `5`. That old number is gone now. The memory at `[rbx+r10*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x5` and is now `0x32`. `rip` was `0x5555555551b6` and is now `0x5555555551ba`. The instruction is 4 bytes long (`42 8b 14 93`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 86 of 400, line 99: `mov [rbx+r10*4], ecx`

*put the small one there*

```text
(gdb) x/i $rip
=> 0x5555555551ba <Quick_Sort.Quick_Sort_Look+12>:    mov    DWORD PTR [rbx+r10*4],ecx
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x14               20                     r11 0x1                1                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551be     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r10` holds `0`. It calculates `rbx+r10*4` and gets `0x555555558014`. That is the place that we call `Numbers`. It copies 4 bytes from `ecx` into the memory at `[rbx+r10*4]`. The number is 20 (in hex `0x14`). Before, the memory at `[rbx+r10*4]` held 50 (in hex `0x32`). That old number is gone now. `ecx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551ba` and is now `0x5555555551be`. The instruction is 4 bytes long (`42 89 0c 93`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558014` (`Numbers`) were `32 00 00 00` and are now `14 00 00 00`. The lowest byte stands first. As a number that is 20 (in hex `0x14`).

#### Step 87 of 400, line 100: `mov [rbx+r11*4], edx`

*put the other one here*

```text
(gdb) x/i $rip
=> 0x5555555551be <Quick_Sort.Quick_Sort_Look+16>:    mov    DWORD PTR [rbx+r11*4],edx
(gdb) x/4xb 0x555555558018
0x555555558018:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x14               20                     r11 0x1                1                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c2     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r11` holds `1`. It calculates `rbx+r11*4` and gets `0x555555558018`. That is the place that we call `Numbers+4`. It copies 4 bytes from `edx` into the memory at `[rbx+r11*4]`. The number is 50 (in hex `0x32`). Before, the memory at `[rbx+r11*4]` held 20 (in hex `0x14`). That old number is gone now. `edx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551be` and is now `0x5555555551c2`. The instruction is 4 bytes long (`42 89 14 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558018` (`Numbers+4`) were `14 00 00 00` and are now `32 00 00 00`. The lowest byte stands first. As a number that is 50 (in hex `0x32`).

#### Step 88 of 400, line 101: `inc r10d`

*one small number more*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <Quick_Sort.Quick_Sort_Look+20>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828       * r10 0x1                1                      ss     0x2b               43
  rcx 0x14               20                     r11 0x1                1                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c5     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x5555555551c2` and is now `0x5555555551c5`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 400, line 103: `inc r11d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Quick_Sort.Quick_Sort_Skip>:    inc    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x14               20                   * r11 0x2                2                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c8     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r11d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r11` was `0x1` and is now `0x2`. `rip` was `0x5555555551c5` and is now `0x5555555551c8`. The instruction is 3 bytes long (`41 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 400, line 104: `cmp r11d, r13d`

*compare with the last index*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <Quick_Sort.Quick_Sort_Skip+3>:    cmp    r11d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x14               20                     r11 0x2                2                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551cb     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds `2`, with `r13d`, which holds `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`45 39 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 400, line 105: `jl .Quick_Sort_Look`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551cb <Quick_Sort.Quick_Sort_Skip+6>:    jl     0x5555555551ae <Quick_Sort.Quick_Sort_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x14               20                     r11 0x2                2                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ae     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551cb` and is now `0x5555555551ae`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 400, line 95: `mov ecx, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Quick_Sort.Quick_Sort_Look>:    mov    ecx,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x50               80                     r11 0x2                2                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b2     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r11` holds `2`. It calculates `rbx+r11*4` and gets `0x55555555801c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `ecx`. The number is 80 (in hex `0x50`). Before, `ecx` held 20 (in hex `0x14`). That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x14` and is now `0x50`. `rip` was `0x5555555551ae` and is now `0x5555555551b2`. The instruction is 4 bytes long (`42 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 93 of 400, line 96: `cmp ecx, eax`

*is it smaller than the judge?*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Quick_Sort.Quick_Sort_Look+4>:    cmp    ecx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x50               80                     r11 0x2                2                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b4     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds 80 (in hex `0x50`), with `eax`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 80 − 30 = 50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551b2` and is now `0x5555555551b4`. The instruction is 2 bytes long (`39 c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 400, line 97: `jge .Quick_Sort_Skip`

*no, it may stay*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <Quick_Sort.Quick_Sort_Look+6>:    jge    0x5555555551c5 <Quick_Sort.Quick_Sort_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x50               80                     r11 0x2                2                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c5     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x5555555551b4` and is now `0x5555555551c5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 400, line 103: `inc r11d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Quick_Sort.Quick_Sort_Skip>:    inc    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x50               80                   * r11 0x3                3                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c8     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r11d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r11` was `0x2` and is now `0x3`. `rip` was `0x5555555551c5` and is now `0x5555555551c8`. The instruction is 3 bytes long (`41 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 400, line 104: `cmp r11d, r13d`

*compare with the last index*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <Quick_Sort.Quick_Sort_Skip+3>:    cmp    r11d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x50               80                     r11 0x3                3                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551cb     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds `3`, with `r13d`, which holds `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`45 39 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 400, line 105: `jl .Quick_Sort_Look`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551cb <Quick_Sort.Quick_Sort_Skip+6>:    jl     0x5555555551ae <Quick_Sort.Quick_Sort_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x50               80                     r11 0x3                3                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ae     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551cb` and is now `0x5555555551ae`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 400, line 95: `mov ecx, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Quick_Sort.Quick_Sort_Look>:    mov    ecx,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x555555558020
0x555555558020:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0xa                10                     r11 0x3                3                      ds     0x0                0
  rdx 0x32               50                     r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x5                5                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b2     <Quick_Sort.Quick_S…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555231
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x555555558020
0x555555558020:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r11` holds `3`. It calculates `rbx+r11*4` and gets `0x555555558020`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `ecx`. The number is 10 (in hex `0xa`). Before, `ecx` held 80 (in hex `0x50`). That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x50` and is now `0xa`. `rip` was `0x5555555551ae` and is now `0x5555555551b2`. The instruction is 4 bytes long (`42 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

**This page shows the steps 85 to 150 of the 423 steps of `insertion`.** You find all of them in the extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf).

**This page shows the steps 1 to 98 of the 400 steps of `quick`.** You find all of them in the extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf).

---

## More Programs

The extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf) shows the steps of the other programs of this chapter, too: `broken` (125), `counting` (148), `far` (141), `fixed` (129), `merge` (130), `order` (16).

[Back to Week 58](WEEK058.md)
