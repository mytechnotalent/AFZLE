# Week 39a: Every Line and Every Step in GDB

This is the second notebook of [Week 39](WEEK039.md), *The Linux x64 Calling Convention: Alignment, Numbers with a Point and the C Library*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 38a](../WEEK038/WEEK038a.md) has stopped. There you also find the source code of `many`, and the way into `gdb`.

#### Step 1 of 14, line 42: `sub rsp, 24`

*two places and 8 more*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main.main_Register…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 24 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 14, line 44: `lea rdi, [Text]`

*place 1: the line*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Registers>:    lea    rdi,[rip+0x2ec5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514b     <main.main_Register…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555144` and is now `0x55555555514b`. The instruction is 7 bytes long (`48 8d 3d c5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 14, line 45: `mov esi, 1`

*place 2: first number*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Registers+7>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555150     <main.main_Register…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x1`. `rip` was `0x55555555514b` and is now `0x555555555150`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 14, line 46: `mov edx, 2`

*place 3: second number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Registers+12>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555155     <main.main_Register…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x2`. `rip` was `0x555555555150` and is now `0x555555555155`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 14, line 47: `mov ecx, 3`

*place 4: third number*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Registers+17>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Register…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557dc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x3`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 14, line 48: `mov r8d, 4`

*place 5: fourth number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Registers+22>:    mov    r8d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Register…   gs_base 0x0                0
* r8  0x4                4                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `4` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xf7e12680`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffff7e12680` and is now `0x4`. `rip` was `0x55555555515a` and is now `0x555555555160`. The instruction is 6 bytes long (`41 b8 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 14, line 49: `mov r9d, 5`

*place 6: fifth number*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Registers+28>:    mov    r9d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408      * r9  0x5                5                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555166     <main.main_Stack>   gs_base 0x0                0
  r8  0x4                4                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `r9d`. That fills 4 bytes. Before, `r9d` held `0xf7e13fa0`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7ffff7e13fa0` and is now `0x5`. `rip` was `0x555555555160` and is now `0x555555555166`. The instruction is 6 bytes long (`41 b9 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 14, line 51: `mov qword [rsp], 6`

*place 7: sixth number*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Stack>:    mov    QWORD PTR [rsp],0x6
(gdb) x/8xb 0x7fffffffe9b0
0x7fffffffe9b0:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x5                5                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Stack+8>   gs_base 0x0                0
  r8  0x4                4                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000006    0x0000000000000000
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/8xb 0x7fffffffe9b0
0x7fffffffe9b0:    0x06    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe9b0`. That is the address: `0x7fffffffe9b0`. It puts the number `6` into the memory at `[rsp]`. That fills 8 bytes. Before, the memory at `[rsp]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x555555555166` and is now `0x55555555516e`. The instruction is 8 bytes long (`48 c7 04 24 06 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe9b0` were `00 00 00 00 00 00 00 00` and are now `06 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `6`.

#### Step 9 of 14, line 52: `mov qword [rsp+8], 7`

*place 8: seventh number*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Stack+8>:    mov    QWORD PTR [rsp+0x8],0x7
(gdb) x/8xb 0x7fffffffe9b8
0x7fffffffe9b8:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x5                5                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Stack+17>   gs_base 0x0                0
  r8  0x4                4                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000006    0x0000000000000007
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/8xb 0x7fffffffe9b8
0x7fffffffe9b8:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe9b0`. It calculates `rsp+0x8` and gets `0x7fffffffe9b8`. It puts the number `7` into the memory at `[rsp+8]`. That fills 8 bytes. Before, the memory at `[rsp+8]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555516e` and is now `0x555555555177`. The instruction is 9 bytes long (`48 c7 44 24 08 07 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe9b8` were `00 00 00 00 00 00 00 00` and are now `07 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `7`.

#### Step 10 of 14, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Stack+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x5                5                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555179     <main.main_Stack+19>   gs_base 0x0                0
  r8  0x4                4                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000006    0x0000000000000007
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555177` and is now `0x555555555179`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 14, line 54: `call printf wrt ..plt`

*show all of them*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Stack+19>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555517e
(gdb) continue
(gdb) info registers
* rax 0xe                14                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000006    0x0000000000000007
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xe`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x1` and is now `0x5`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x4` and is now `0xa`. `r9` was `0x5` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555179` and is now `0x55555555517e`. The instruction is 5 bytes long (`e8 b2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 14, line 56: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000006    0x0000000000000007
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x55555555517e` and is now `0x555555555180`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 14, line 57: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Pop_Registers+2>:    add    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555184     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 24 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555180` and is now `0x555555555184`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 14, line 58: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xcc80260a7eda863b
(gdb) x/22xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x555555558018:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x555555558020:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555184` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `library.asm`: the source code

```nasm
;
; FILE: library.asm
;
; DESCRIPTION:
; Uses three functions of the C library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern atoi                                                     ; turns text into a number
extern printf                                                   ; writes text on the screen
extern strlen                                                   ; counts the letters of a text
extern toupper                                                  ; makes a letter large

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name:
  db        "fightervex", 0                                     ; some text
Digits:
  db        "35", 0                                             ; a number, written as text
Text:
  db        "%d letters, number %d, letter %c", 10, 0           ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calls strlen, atoi and toupper, and shows what they give.
;
; @details rbx, r12 and r13 keep the results over the other calls.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
.main_Length:
  lea       rdi, [Name]                                         ; load address of the text
  call      strlen wrt ..plt                                    ; count its letters
  mov       ebx, eax                                            ; keep the result
.main_Number:
  lea       rdi, [Digits]                                       ; load address of the digits
  call      atoi wrt ..plt                                      ; turn them into a number
  mov       r12d, eax                                           ; keep the result
.main_Letter:
  movzx     edi, byte [Name]                                    ; load the first letter
  call      toupper wrt ..plt                                   ; make it large
  mov       r13d, eax                                           ; keep the result
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the length
  mov       edx, r12d                                           ; load the number
  mov       ecx, r13d                                           ; load the letter
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r13                                                 ; pop r13 from the stack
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
| 14       | `extern atoi`                                             | `atoi` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `extern strlen`                                           | `strlen` is not in this file. The linker finds it in a library. |
| 17       | `extern toupper`                                          | `toupper` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Name:`                                                   | A name for the memory that follows. In the code, `Name` is the address of its first byte, and `[Name]` is what lies there. |
| 27       | `db "fightervex", 0`                                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Digits:`                                                 | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 29       | `db "35", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 31       | `db "%d letters, number %d, letter %c", 10, 0`            | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                                                   | The function `main` begins here. What it does: Calls strlen, atoi and toupper, and shows what they give. |
| 48       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `.main_Length:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Length`. |
| 53       | `lea rdi, [Name]`                                         | It works out the address of `Name` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `call strlen wrt ..plt`                                   | It calls the function `strlen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `strlen`. When `strlen` is done, its `ret` comes back to the next line. What `strlen` does: counts the letters of a text. The words `wrt ..plt` let the linker find it in a library. |
| 55       | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 56       | `.main_Number:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Number`. |
| 57       | `lea rdi, [Digits]`                                       | It works out the address of `Digits` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `call atoi wrt ..plt`                                     | It calls the function `atoi`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `atoi`. When `atoi` is done, its `ret` comes back to the next line. What `atoi` does: turns text into a number. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `mov r12d, eax`                                           | It copies the number in `eax` into `r12d`. `eax` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 60       | `.main_Letter:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Letter`. |
| 61       | `movzx edi, byte [Name]`                                  | It copies the number in memory at the place that is called `Name` (1 byte) into the larger register `edi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 62       | `call toupper wrt ..plt`                                  | It calls the function `toupper`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `toupper`. When `toupper` is done, its `ret` comes back to the next line. What `toupper` does: makes a letter large. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `mov r13d, eax`                                           | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 64       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 65       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 67       | `mov edx, r12d`                                           | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 68       | `mov ecx, r13d`                                           | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 69       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 71       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 72       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 73       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 74       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 75       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 82       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `library` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK039
$ nasm -f elf64 library.asm
$ gcc library.o -o library
$ gdb -q ./library
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555170 in main ()
(gdb) x/i $rip
=> 0x555555555170 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 39 library
```

#### Step 1 of 23, line 49: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 23, line 50: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555171 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555173     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555170    0x00007fffffffea20
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeae8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `e8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeae8`.

#### Step 3 of 23, line 51: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555173 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555175     <main.main_Length>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555173` and is now `0x555555555175`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 23, line 53: `lea rdi, [Name]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Length>:    lea    rdi,[rip+0x2e94]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517c     <main.main_Length+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Name`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555175` and is now `0x55555555517c`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 23, line 54: `call strlen wrt ..plt`

*count its letters*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Length+7>:    call   0x555555555040 <strlen@plt>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
* rdx 0x555555558010     93824992247824         r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555181     <main.main_Length+1…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `strlen wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0xa`. `rdx` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`e8 bf fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 23, line 55: `mov ebx, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Length+12>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x555555558010     93824992247824         r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555183     <main.main_Number>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 10 (in hex `0xa`). Before, `ebx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0xa`. `rip` was `0x555555555181` and is now `0x555555555183`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 23, line 57: `lea rdi, [Digits]`

*load address of the digits*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Number>:    lea    rdi,[rip+0x2e91]        # 0x55555555801b
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x555555558010     93824992247824         r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801b     93824992247835         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518a     <main.main_Number+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801b` goes into `rdi`. This is the address of `Digits`.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x55555555801b`. `rip` was `0x555555555183` and is now `0x55555555518a`. The instruction is 7 bytes long (`48 8d 3d 91 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 23, line 58: `call atoi wrt ..plt`

*turn them into a number*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Number+7>:    call   0x555555555060 <atoi@plt>
(gdb) nexti
(gdb) info registers
* rax 0x23               35                   * r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
* rcx 0x55555555801d     93824992247837       * r11 0x1999999999999999 1844674407370955161    ds     0x0                0
* rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518f     <main.main_Number+1…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `atoi wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 35 (in hex `0x23`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xa` and is now `0x23`. `rcx` was `0x555555557da8` and is now `0x55555555801d`. `rdx` was `0x555555558010` and is now `0x5`. `rsi` was `0x7fffffffeae8` and is now `0x23`. `rdi` was `0x55555555801b` and is now `0xa`. `r8` was `0x7ffff7e12680` and is now `0x0`. `r9` was `0x7ffff7e13fa0` and is now `0x55555555801b`. `r11` was `0x203` and is now `0x1999999999999999`. `rip` was `0x55555555518a` and is now `0x55555555518f`. The instruction is 5 bytes long (`e8 d1 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 23, line 59: `mov r12d, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Number+12>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555801d     93824992247837         r11 0x1999999999999999 1844674407370955161    ds     0x0                0
  rdx 0x5                5                    * r12 0x23               35                     es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555192     <main.main_Letter>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 35 (in hex `0x23`). Before, `r12d` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeae8` and is now `0x23`. `rip` was `0x55555555518f` and is now `0x555555555192`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 23, line 61: `movzx edi, byte [Name]`

*load the first letter*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Letter>:    movzx  edi,BYTE PTR [rip+0x2e77]        # 0x555555558010
(gdb) x/1xb 0x555555558010
0x555555558010:    0x66
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555801d     93824992247837         r11 0x1999999999999999 1844674407370955161    ds     0x0                0
  rdx 0x5                5                      r12 0x23               35                     es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
* rdi 0x66               102                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555199     <main.main_Letter+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/1xb 0x555555558010
0x555555558010:    0x66
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Name`. It takes the small number 102 (in hex `0x66`) from the memory at `[Name]` (1 byte) and puts it into the larger `edi` (4 bytes). The new upper bits are filled with 0. The result is 102 (in hex `0x66`).
- **Registers:**  `rdi` was `0xa` and is now `0x66`. `rip` was `0x555555555192` and is now `0x555555555199`. The instruction is 7 bytes long (`0f b6 3d 77 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Name`): `66`. The lowest byte stands first. Reading does not change them.

#### Step 11 of 23, line 62: `call toupper wrt ..plt`

*make it large*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Letter+7>:    call   0x555555555030 <toupper@plt>
(gdb) nexti
(gdb) info registers
* rax 0x46               70                     r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555801d     93824992247837         r11 0x1999999999999999 1844674407370955161    ds     0x0                0
* rdx 0x7ffff7dc1dc0     140737351785920        r12 0x23               35                     es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x66               102                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519e     <main.main_Letter+1…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x293              [ CF AF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `toupper wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 70 (in hex `0x46`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x23` and is now `0x46`. `rdx` was `0x5` and is now `0x7ffff7dc1dc0`. `rip` was `0x555555555199` and is now `0x55555555519e`. The instruction is 5 bytes long (`e8 92 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 23, line 63: `mov r13d, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x55555555519e <main.main_Letter+12>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555801d     93824992247837         r11 0x1999999999999999 1844674407370955161    ds     0x0                0
  rdx 0x7ffff7dc1dc0     140737351785920        r12 0x23               35                     es     0x0                0
  rsi 0x23               35                   * r13 0x46               70                     fs     0x0                0
  rdi 0x66               102                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a1     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is 70 (in hex `0x46`). Before, `r13d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x46`. `rip` was `0x55555555519e` and is now `0x5555555551a1`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 23, line 65: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main.main_Show>:    lea    rdi,[rip+0x2e76]        # 0x55555555801e
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555801d     93824992247837         r11 0x1999999999999999 1844674407370955161    ds     0x0                0
  rdx 0x7ffff7dc1dc0     140737351785920        r12 0x23               35                     es     0x0                0
  rsi 0x23               35                     r13 0x46               70                     fs     0x0                0
* rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <main.main_Show+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801e` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x66` and is now `0x55555555801e`. `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`48 8d 3d 76 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 23, line 66: `mov esi, ebx`

*load the length*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <main.main_Show+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555801d     93824992247837         r11 0x1999999999999999 1844674407370955161    ds     0x0                0
  rdx 0x7ffff7dc1dc0     140737351785920        r12 0x23               35                     es     0x0                0
* rsi 0xa                10                     r13 0x46               70                     fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551aa     <main.main_Show+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 10 (in hex `0xa`). Before, `esi` held 35 (in hex `0x23`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x23` and is now `0xa`. `rip` was `0x5555555551a8` and is now `0x5555555551aa`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 23, line 67: `mov edx, r12d`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551aa <main.main_Show+9>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555801d     93824992247837         r11 0x1999999999999999 1844674407370955161    ds     0x0                0
* rdx 0x23               35                     r12 0x23               35                     es     0x0                0
  rsi 0xa                10                     r13 0x46               70                     fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ad     <main.main_Show+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 35 (in hex `0x23`). Before, `edx` held `0xf7dc1dc0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff7dc1dc0` and is now `0x23`. `rip` was `0x5555555551aa` and is now `0x5555555551ad`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 23, line 68: `mov ecx, r13d`

*load the letter*

```text
(gdb) x/i $rip
=> 0x5555555551ad <main.main_Show+12>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
* rcx 0x46               70                     r11 0x1999999999999999 1844674407370955161    ds     0x0                0
  rdx 0x23               35                     r12 0x23               35                     es     0x0                0
  rsi 0xa                10                     r13 0x46               70                     fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b0     <main.main_Show+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is 70 (in hex `0x46`). Before, `ecx` held `0x5555801d`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x55555555801d` and is now `0x46`. `rip` was `0x5555555551ad` and is now `0x5555555551b0`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 23, line 69: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main.main_Show+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x55555555801b     93824992247835         cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x46               70                     r11 0x1999999999999999 1844674407370955161    ds     0x0                0
  rdx 0x23               35                     r12 0x23               35                     es     0x0                0
  rsi 0xa                10                     r13 0x46               70                     fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b2     <main.main_Show+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 70 (in hex `0x46`).
- **Registers:**  `rax` was `0x46` and is now `0x0`. `rip` was `0x5555555551b0` and is now `0x5555555551b2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 23, line 70: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main.main_Show+17>:    call   0x555555555050 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551b7
(gdb) continue
(gdb) info registers
* rax 0x20               32                   * r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                   * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x23               35                     es     0x0                0
* rsi 0x7fffffffe7f0     140737488349168        r13 0x46               70                     fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b7     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x46` and is now `0x0`. `rdx` was `0x23` and is now `0x0`. `rsi` was `0xa` and is now `0x7fffffffe7f0`. `rdi` was `0x55555555801e` and is now `0x7fffffffe7c0`. `r8` was `0x0` and is now `0x20`. `r9` was `0x55555555801b` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x1999999999999999` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`e8 99 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 23, line 72: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x23               35                     es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x46               70                     fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b9     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 23, line 73: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x23               35                     es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551bb     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555170    0x00007fffffffea20
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `r13` was `0x46` and is now `0x1`. `rip` was `0x5555555551b9` and is now `0x5555555551bb`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 23, line 74: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551bb <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551bd     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeae8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x23` and is now `0x7fffffffeae8`. `rip` was `0x5555555551bb` and is now `0x5555555551bd`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `e8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 23, line 75: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551be     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555170    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0xa` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551bd` and is now `0x5555555551be`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 23, line 76: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551be <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555170
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x40431fdeb00c149a
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x555555558018:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x555555558020:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x555555558028:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x555555558030:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x555555558038:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551be` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [27-convention.pdf](../textbook/steps/27-convention.pdf) shows the steps of the other programs of this chapter, too: `box` (34), `broken` (10), `digit` (18), `five` (15), `fixed` (10), `order` (9).

[Back to Week 39](WEEK039.md)
