# Week 11a: Every Line and Every Step in GDB

This is the second notebook of [Week 11](WEEK011.md), *The Processor: Jumping Another Way and the Sixteen Registers*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 10a](../WEEK010/WEEK010a.md) has stopped. There you also find the source code of `tiny`, and the way into `gdb`.

#### Step 31 of 65, line 71: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Show>:    lea    rdi,[rip+0x2ea2]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x2                2                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main.main_Show+7>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 3d a2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 65, line 72: `mov esi, ebx`

*load the place*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Show+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
* rsi 0x2                2                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <main.main_Show+9>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `2`. Before, `esi` held `0xffffe800` (with a sign that is -6144). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x2`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 65, line 73: `mov edx, r13d`

*load the instruction*

```text
(gdb) x/i $rip
=> 0x555555555178 <main.main_Show+9>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2                2                      r12 0x8                8                      es     0x0                0
  rsi 0x2                2                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <main.main_Show+12>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `2`. Before, `edx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x555555555178` and is now `0x55555555517b`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 65, line 74: `mov ecx, r12d`

*load the box*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Show+12>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
* rcx 0x8                8                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x8                8                      es     0x0                0
  rsi 0x2                2                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Show+15>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `8`. Before, `ecx` held `3`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x3` and is now `0x8`. `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 65, line 75: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Show+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x8                8                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x8                8                      es     0x0                0
  rsi 0x2                2                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <main.main_Show+17>   gs_base 0x0                0
  r8  0x1e               30                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517e` and is now `0x555555555180`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 65, line 76: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Show+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x8                8                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Show+22>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 30 (in hex `0x1e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1e`. `rcx` was `0x8` and is now `0x0`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `r8` was `0x1e` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 ab fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 65, line 77: `add ebx, 2`

*go to the next instruction*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Show+22>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
* rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Show+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `ebx` held `2`. The processor calculates 2 + 2 = 4 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x2` and is now `0x4`. `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 65, line 78: `jmp .main_Fetch`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Show+25>:    jmp    0x55555555514a <main.main_Fetch>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514a     <main.main_Fetch>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Fetch`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555188` and is now `0x55555555514a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 65, line 57: `lea rax, [Program]`

*load address of the program*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Fetch>:    lea    rax,[rip+0x2ebf]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555151     <main.main_Fetch+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Program`.
- **Registers:**  `rax` was `0x1e` and is now `0x555555558010`. `rip` was `0x55555555514a` and is now `0x555555555151`. The instruction is 7 bytes long (`48 8d 05 bf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 65, line 58: `movzx r13d, byte [rax+rbx]`

*fetch the instruction*

```text
(gdb) x/i $rip
=> 0x555555555151 <main.main_Fetch+7>:    movzx  r13d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x02
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555156     <main.main_Fetch+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558014
0x555555558014:    0x02
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `4`. It calculates `rax+rbx` and gets `0x555555558014`. That is the place that we call `Program+4`. It takes the small number `2` from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555156`. The instruction is 5 bytes long (`44 0f b6 2c 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Program+4`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 41 of 65, line 59: `movzx ecx, byte [rax+rbx+1]`

*fetch its number*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Fetch+12>:    movzx  ecx,BYTE PTR [rax+rbx*1+0x1]
(gdb) x/1xb 0x555555558015
0x555555558015:    0x22
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
* rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Decode>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558015
0x555555558015:    0x22
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `4`. It calculates `rax+rbx+0x1` and gets `0x555555558015`. That is the place that we call `Program+5`. It takes the small number 34 (in hex `0x22`) from the memory at `[rax+rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is 34 (in hex `0x22`).
- **Registers:**  `rcx` was `0x0` and is now `0x22`. `rip` was `0x555555555156` and is now `0x55555555515b`. The instruction is 5 bytes long (`0f b6 4c 18 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558015` (`Program+5`): `22`. The lowest byte stands first. Reading does not change them.

#### Step 42 of 65, line 61: `cmp r13d, STOP`

*is it STOP?*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Decode>:    cmp    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Decode+4>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with the number `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`41 83 fd 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 65, line 62: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Decode+4>:    je     0x55555555518a <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <main.main_Decode+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`74 29`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 65, line 63: `cmp r13d, LOAD`

*is it LOAD?*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Decode+6>:    cmp    r13d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Decode+1…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555161` and is now `0x555555555165`. The instruction is 4 bytes long (`41 83 fd 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 65, line 64: `je .main_Load`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Decode+10>:    je     0x55555555516c <main.main_Load>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Plus>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555167`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 65, line 66: `add r12d, ecx`

*execute PLUS*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Plus>:    add    r12d,ecx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516a     <main.main_Plus+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `r12d` held `8`. `ecx` holds 34 (in hex `0x22`). The processor calculates 8 + 34 = 42 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x8` and is now `0x2a`. `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`41 01 cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 65, line 67: `jmp .main_Show`

*go on*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Plus+3>:    jmp    0x55555555516f <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516f     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555516a` and is now `0x55555555516f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 65, line 71: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Show>:    lea    rdi,[rip+0x2ea2]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main.main_Show+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 3d a2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 65, line 72: `mov esi, ebx`

*load the place*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Show+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
* rsi 0x4                4                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <main.main_Show+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `4`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x4`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 65, line 73: `mov edx, r13d`

*load the instruction*

```text
(gdb) x/i $rip
=> 0x555555555178 <main.main_Show+9>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x22               34                     r11 0x0                0                      ds     0x0                0
* rdx 0x2                2                      r12 0x2a               42                     es     0x0                0
  rsi 0x4                4                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <main.main_Show+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `2`. Before, `edx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x555555555178` and is now `0x55555555517b`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 65, line 74: `mov ecx, r12d`

*load the box*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Show+12>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
* rcx 0x2a               42                     r11 0x0                0                      ds     0x0                0
  rdx 0x2                2                      r12 0x2a               42                     es     0x0                0
  rsi 0x4                4                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Show+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is 42 (in hex `0x2a`). Before, `ecx` held 34 (in hex `0x22`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x22` and is now `0x2a`. `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 65, line 75: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Show+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x2a               42                     r11 0x0                0                      ds     0x0                0
  rdx 0x2                2                      r12 0x2a               42                     es     0x0                0
  rsi 0x4                4                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <main.main_Show+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517e` and is now `0x555555555180`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 65, line 76: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Show+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x1f               31                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Show+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 31 (in hex `0x1f`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1f`. `rcx` was `0x2a` and is now `0x0`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x4` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 ab fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 65, line 77: `add ebx, 2`

*go to the next instruction*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Show+22>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1f               31                     r9  0x0                0                      cs     0x33               51
* rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Show+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `ebx` held `4`. The processor calculates 4 + 2 = 6 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x4` and is now `0x6`. `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 65, line 78: `jmp .main_Fetch`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Show+25>:    jmp    0x55555555514a <main.main_Fetch>
(gdb) stepi
(gdb) info registers
  rax 0x1f               31                     r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514a     <main.main_Fetch>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Fetch`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555188` and is now `0x55555555514a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 65, line 57: `lea rax, [Program]`

*load address of the program*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Fetch>:    lea    rax,[rip+0x2ebf]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555151     <main.main_Fetch+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Program`.
- **Registers:**  `rax` was `0x1f` and is now `0x555555558010`. `rip` was `0x55555555514a` and is now `0x555555555151`. The instruction is 7 bytes long (`48 8d 05 bf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 65, line 58: `movzx r13d, byte [rax+rbx]`

*fetch the instruction*

```text
(gdb) x/i $rip
=> 0x555555555151 <main.main_Fetch+7>:    movzx  r13d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558016
0x555555558016:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185      * r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555156     <main.main_Fetch+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558016
0x555555558016:    0x00
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `6`. It calculates `rax+rbx` and gets `0x555555558016`. That is the place that we call `Program+6`. It takes the small number `0` from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r13` was `0x2` and is now `0x0`. `rip` was `0x555555555151` and is now `0x555555555156`. The instruction is 5 bytes long (`44 0f b6 2c 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558016` (`Program+6`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 58 of 65, line 59: `movzx ecx, byte [rax+rbx+1]`

*fetch its number*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Fetch+12>:    movzx  ecx,BYTE PTR [rax+rbx*1+0x1]
(gdb) x/1xb 0x555555558017
0x555555558017:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Decode>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558017
0x555555558017:    0x00
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `6`. It calculates `rax+rbx+0x1` and gets `0x555555558017`. That is the place that we call `Program+7`. It takes the small number `0` from the memory at `[rax+rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555515b`. The instruction is 5 bytes long (`0f b6 4c 18 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558017` (`Program+7`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 59 of 65, line 61: `cmp r13d, STOP`

*is it STOP?*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Decode>:    cmp    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Decode+4>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`41 83 fd 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 65, line 62: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Decode+4>:    je     0x55555555518a <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555515f` and is now `0x55555555518a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 65, line 80: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555518a` and is now `0x55555555518c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 65, line 81: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2a               42                     es     0x0                0
  rsi 0x7fffffffe801     140737488349185      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555518e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `r13` was `0x0` and is now `0x1`. `rip` was `0x55555555518c` and is now `0x55555555518e`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 65, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555190     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0x2a` and is now `0x7fffffffeaf8`. `rip` was `0x55555555518e` and is now `0x555555555190`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 65, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555191     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x6` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555190` and is now `0x555555555191`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 65, line 84: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555191 <main.main_Pop_Registers+7>:    ret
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
0x7fffffffea00:    0x0000000000000000    0x76a40b063027df26
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555191` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 31 to 65 of the 65 steps of `tiny`.** You find all of them in the extra book [09-processor.pdf](../textbook/steps/09-processor.pdf).

---

## More Programs

The extra book [09-processor.pdf](../textbook/steps/09-processor.pdf) shows the steps of the other programs of this chapter, too: `less` (87).

[Back to Week 11](WEEK011.md)
