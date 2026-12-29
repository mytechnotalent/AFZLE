# Week 82a: Every Line and Every Step in GDB

This is the second notebook of [Week 82](WEEK082.md), *Walls: Three Pieces and Doors That Need No Code*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 81a](../WEEK081/WEEK081a.md) has stopped. There you also find the source code of `door`, and the way into `gdb`.

#### Step 26 of 98, line 117: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c74 <main.main_Right+5>:    call   0x555555562e16 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c79     <main.main_Right+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c74` and is now `0x555555562c79`. The instruction is 5 bytes long (`e8 9d 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 98, line 118: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c79 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c7b     <main.main_Right+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c79` and is now `0x555555562c7b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 98, line 119: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c7b <main.main_Right+12>:    je     0x555555562ca1 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562ca1     <main.main_Fly>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562ca1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 98, line 126: `mov edi, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca1 <main.main_Fly>:    mov    edi,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562ca6     <main.main_Fly+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It puts the number 265 (in hex `0x109`) into `edi`. That fills 4 bytes. Before, `edi` held 262 (in hex `0x106`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x106` and is now `0x109`. `rip` was `0x555555562ca1` and is now `0x555555562ca6`. The instruction is 5 bytes long (`bf 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 98, line 127: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562ca6 <main.main_Fly+5>:    call   0x555555562e16 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cab     <main.main_Fly+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562ca6` and is now `0x555555562cab`. The instruction is 5 bytes long (`e8 6b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 98, line 128: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562cab <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cad     <main.main_Fly+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cab` and is now `0x555555562cad`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 98, line 129: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cad <main.main_Fly+12>:    je     0x555555562cf7 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cf7     <main.main_World>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cad` and is now `0x555555562cf7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 98, line 141: `mov r10, [Sector_List+List.items]`

*load address of the rooms*

```text
(gdb) x/i $rip
=> 0x555555562cf7 <main.main_World>:    mov    r10,QWORD PTR [rip+0x18260a]        # 0x5555556e5308
(gdb) x/8xb 0x5555556e5308
0x5555556e5308:    0x50    0x72    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cfe     <main.main_World+7>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e5308
0x5555556e5308:    0x50    0x72    0x97    0x57    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5308`. It copies 8 bytes from the memory at `[Sector_List+List.items]` into `r10`. The number is `0x555557977250`. Before, `r10` held `0x5555556e209c`. That old number is gone now. The memory at `[Sector_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x5555556e209c` and is now `0x555557977250`. `rip` was `0x555555562cf7` and is now `0x555555562cfe`. The instruction is 7 bytes long (`4c 8b 15 0a 26 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5308`: `50 72 97 57 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555557977250`.

#### Step 34 of 98, line 142: `movss xmm0, [Door_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x555555562cfe <main.main_World+7>:    movss  xmm0,DWORD PTR [rip+0x17f369]        # 0x5555556e206f
(gdb) x/4xb 0x5555556e206f
0x5555556e206f:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d06     <main.main_World+15>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e206f
0x5555556e206f:    0x00    0x00    0x20    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e206f`. That is the place that we call `Door_Speed`. It copies one float, 4 bytes, from the memory at `[Door_Speed]` into `xmm0`. The number is 40. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562cfe` and is now `0x555555562d06`. The instruction is 8 bytes long (`f3 0f 10 05 69 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e206f` (`Door_Speed`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 35 of 98, line 143: `mulss xmm0, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x555555562d06 <main.main_World+15>:    mulss  xmm0,DWORD PTR [rip+0x32d2ea]        # 0x55555588fff8
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d0e     <main.main_World+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588fff8`. It calculates with the lowest float of each register: 40 × 0.01666667 = 0.6666667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562d06` and is now `0x555555562d0e`. The instruction is 8 bytes long (`f3 0f 59 05 ea d2 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588fff8`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 36 of 98, line 144: `addss xmm0, [r10+DOOR_ROOM*Sector_size+Sector.ceiling]`

*add the height*

```text
(gdb) x/i $rip
=> 0x555555562d0e <main.main_World+23>:    addss  xmm0,DWORD PTR [r10+0xac]
(gdb) x/4xb 0x5555579772fc
0x5555579772fc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d17     <main.main_World+32>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555579772fc
0x5555579772fc:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. `r10` holds `0x555557977250`. It calculates `r10+0xac` and gets `0x5555579772fc`. It calculates with the lowest float of each register: 0.6666667 + 0 = 0.6666667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562d0e` and is now `0x555555562d17`. The instruction is 9 bytes long (`f3 41 0f 58 82 ac 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555579772fc`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 37 of 98, line 145: `minss xmm0, [Highest]`

*no higher than that*

```text
(gdb) x/i $rip
=> 0x555555562d17 <main.main_World+32>:    minss  xmm0,DWORD PTR [rip+0x17f34c]        # 0x5555556e206b
(gdb) x/4xb 0x5555556e206b
0x5555556e206b:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d1f     <main.main_World+40>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e206b
0x5555556e206b:    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e206b`. That is the place that we call `Highest`. It compares 0.6666667 and 120, and keeps the smaller one: 0.6666667.
- **Registers:**  `rip` was `0x555555562d17` and is now `0x555555562d1f`. The instruction is 8 bytes long (`f3 0f 5d 05 4c f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e206b` (`Highest`): `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 38 of 98, line 146: `movss [r10+DOOR_ROOM*Sector_size+Sector.ceiling], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562d1f <main.main_World+40>:    movss  DWORD PTR [r10+0xac],xmm0
(gdb) x/4xb 0x5555579772fc
0x5555579772fc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d28     <main.main_World+49>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555579772fc
0x5555579772fc:    0xab    0xaa    0x2a    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. `r10` holds `0x555557977250`. It calculates `r10+0xac` and gets `0x5555579772fc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[r10+DOOR_ROOM*Sector_size+Sector.ceiling]`. The number is 0.6666667.
- **Registers:**  `rip` was `0x555555562d1f` and is now `0x555555562d28`. The instruction is 9 bytes long (`f3 41 0f 11 82 ac 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555579772fc` were `00 00 00 00` and are now `ab aa 2a 3f`. The lowest byte stands first. As a float that is 0.6666667.

#### Step 39 of 98, line 147: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562d28 <main.main_World+49>:    call   0x555555565c90 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d2d     <main.main_World+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562d28` and is now `0x555555562d2d`. The instruction is 5 bytes long (`e8 63 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 98, line 148: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562d2d <main.main_World+54>:    call   0x55555556608e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d32     <main.main_World+59>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_double = {0xfffffbff000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0xff, 0xfb, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_int64 = {0xfffffbff000c6908, 0x0}, uint128 = 0xfffffbff000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_double = {0x3f80003c, 0xc396004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x96, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_int64 = {0x3f80003c, 0xc396004600000000}, uint128 = 0xc396004600000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x8000000080000000, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x8000000080000000, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v8_half = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v4_float = {0x0, 0xbf80001e, 0x0, 0x4340002d}, v2_double = {0xbf80001e00000000, 0x4340002d00000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1e, 0x0, 0x80, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x2d, 0x0, 0x40, 0x43}, v8_int16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v4_int32 = {0x0, 0xbf80001e, 0x0, 0x4340002d}, v2_int64 = {0xbf80001e00000000, 0x4340002d00000000}, uint128 = 0x4340002d00000000bf80001e00000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x2` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x1` and is now `0xb44`. `rdi` was `0x109` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x5555579562a0`. `rip` was `0x555555562d2d` and is now `0x555555562d32`. The instruction is 5 bytes long (`e8 5c 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 98, line 149: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562d32 <main.main_World+59>:    call   0x55555556671f <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ec8     93824996105928         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd388     93824996070280         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ec8     93824996105928         r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d37     <main.main_World+64>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f0d7a, 0x0, 0x0, 0x0}, v2_double = {0xbf7f0d7a, 0x0}, v16_int8 = {0x7a, 0xd, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f0d7a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f0d7a, 0x0}, uint128 = 0xbf7f0d7a}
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
- **Registers:**  `rax` was `0x3` and is now `0x555555905ec8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905ec8`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043450`. `r8` was `0xb44` and is now `0x5555580a4d10`. `r10` was `0x555557977250` and is now `0x5555558fd388`. `rip` was `0x555555562d32` and is now `0x555555562d37`. The instruction is 5 bytes long (`e8 e8 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 98, line 150: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562d37 <main.main_World+64>:    call   0x5555555660da <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d3c     <main.main_World+69>   gs_base 0x0                0
* r8  0xb44              2884                 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xc761, 0x12c, 0x0, 0x0, 0xfc00, 0xffff, 0x7800, 0xfffe}, v8_half = {0xc761, 0x12c, 0x0, 0x0, 0xfc00, 0xffff, 0x7800, 0xfffe}, v4_float = {0x12cc761, 0x0, 0xfffffc00, 0xfffe7800}, v2_double = {0x12cc761, 0xfffe7800fffffc00}, v16_int8 = {0x61, 0xc7, 0x2c, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfc, 0xff, 0xff, 0x0, 0x78, 0xfe, 0xff}, v8_int16 = {0xc761, 0x12c, 0x0, 0x0, 0xfc00, 0xffff, 0x7800, 0xfffe}, v4_int32 = {0x12cc761, 0x0, 0xfffffc00, 0xfffe7800}, v2_int64 = {0x12cc761, 0xfffe7800fffffc00}, uint128 = 0xfffe7800fffffc0000000000012cc761}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_double = {0x3f80003c, 0xc396004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x96, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_int64 = {0x3f80003c, 0xc396004600000000}, uint128 = 0xc396004600000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x12ccb80, 0x0, 0x0, 0x0}, v2_double = {0x12ccb80, 0x0}, v16_int8 = {0x80, 0xcb, 0x2c, 0x1, 0x0 <repeats 12 times>}, v8_int16 = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x12ccb80, 0x0, 0x0, 0x0}, v2_int64 = {0x12ccb80, 0x0}, uint128 = 0x12ccb80}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x200, 0x0, 0xff7c, 0xffff, 0x2080, 0x1e, 0xc33f, 0xffff}, v8_half = {0x200, 0x0, 0xff7c, 0xffff, 0x2080, 0x1e, 0xc33f, 0xffff}, v4_float = {0x200, 0xffffff7c, 0x1e2080, 0xffffc33f}, v2_double = {0xffffff7c00000200, 0xffffc33f001e2080}, v16_int8 = {0x0, 0x2, 0x0, 0x0, 0x7c, 0xff, 0xff, 0xff, 0x80, 0x20, 0x1e, 0x0, 0x3f, 0xc3, 0xff, 0xff}, v8_int16 = {0x200, 0x0, 0xff7c, 0xffff, 0x2080, 0x1e, 0xc33f, 0xffff}, v4_int32 = {0x200, 0xffffff7c, 0x1e2080, 0xffffc33f}, v2_int64 = {0xffffff7c00000200, 0xffffc33f001e2080}, uint128 = 0xffffc33f001e2080ffffff7c00000200}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0xfc00, 0xffff, 0x0, 0x0, 0xbf00, 0xffc3, 0x0, 0x0}, v8_half = {0xfc00, 0xffff, 0x0, 0x0, 0xbf00, 0xffc3, 0x0, 0x0}, v4_float = {0xfffffc00, 0x0, 0xffc3bf00, 0x0}, v2_double = {0xfffffc00, 0xffc3bf00}, v16_int8 = {0x0, 0xfc, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf, 0xc3, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xfc00, 0xffff, 0x0, 0x0, 0xbf00, 0xffc3, 0x0, 0x0}, v4_int32 = {0xfffffc00, 0x0, 0xffc3bf00, 0x0}, v2_int64 = {0xfffffc00, 0xffc3bf00}, uint128 = 0xffc3bf0000000000fffffc00}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x12ccb80, 0x0, 0x0, 0x0}, v2_double = {0x12ccb80, 0x0}, v16_int8 = {0x80, 0xcb, 0x2c, 0x1, 0x0 <repeats 12 times>}, v8_int16 = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x12ccb80, 0x0, 0x0, 0x0}, v2_int64 = {0x12ccb80, 0x0}, uint128 = 0x12ccb80}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x2728, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2728, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e2728, 0x0, 0x0, 0x0}, v2_double = {0x3e2728, 0x0}, v16_int8 = {0x28, 0x27, 0x3e, 0x0 <repeats 13 times>}, v8_int16 = {0x2728, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e2728, 0x0, 0x0, 0x0}, v2_int64 = {0x3e2728, 0x0}, uint128 = 0x3e2728}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0xff7c, 0xffff, 0x0, 0x0, 0xc33f, 0xffff}, v8_half = {0x0, 0x0, 0xff7c, 0xffff, 0x0, 0x0, 0xc33f, 0xffff}, v4_float = {0x0, 0xffffff7c, 0x0, 0xffffc33f}, v2_double = {0xffffff7c00000000, 0xffffc33f00000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x7c, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x3f, 0xc3, 0xff, 0xff}, v8_int16 = {0x0, 0x0, 0xff7c, 0xffff, 0x0, 0x0, 0xc33f, 0xffff}, v4_int32 = {0x0, 0xffffff7c, 0x0, 0xffffc33f}, v2_int64 = {0xffffff7c00000000, 0xffffc33f00000000}, uint128 = 0xffffc33f00000000ffffff7c00000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2, 0x2, 0x0, 0x0}, v2_double = {0x200000002, 0x0}, v16_int8 = {0x2, 0x0, 0x0, 0x0, 0x2, 0x0 <repeats 11 times>}, v8_int16 = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2, 0x2, 0x0, 0x0}, v2_int64 = {0x200000002, 0x0}, uint128 = 0x200000002}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ec8` and is now `0x3`. `rcx` was `0xff` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555905ec8` and is now `0x7ffff47a32cd`. `rsi` was `0x0` and is now `0xb44`. `rdi` was `0x555558043450` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d10` and is now `0xb44`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd388` and is now `0x7fffebddc1c8`. `rip` was `0x555555562d37` and is now `0x555555562d3c`. The instruction is 5 bytes long (`e8 9e 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 98, line 151: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562d3c <main.main_World+69>:    call   0x555555564fa4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x18b26            101158               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d41     <main.main_World+74>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4fee, 0x2da, 0x30df, 0x3fe8, 0xaf47, 0xc4c9, 0x77f4, 0x3ff8}, v8_half = {0x4fee, 0x2da, 0x30df, 0x3fe8, 0xaf47, 0xc4c9, 0x77f4, 0x3ff8}, v4_float = {0x2da4fee, 0x3fe830df, 0xc4c9af47, 0x3ff877f4}, v2_double = {0x3fe830df02da4fee, 0x3ff877f4c4c9af47}, v16_int8 = {0xee, 0x4f, 0xda, 0x2, 0xdf, 0x30, 0xe8, 0x3f, 0x47, 0xaf, 0xc9, 0xc4, 0xf4, 0x77, 0xf8, 0x3f}, v8_int16 = {0x4fee, 0x2da, 0x30df, 0x3fe8, 0xaf47, 0xc4c9, 0x77f4, 0x3ff8}, v4_int32 = {0x2da4fee, 0x3fe830df, 0xc4c9af47, 0x3ff877f4}, v2_int64 = {0x3fe830df02da4fee, 0x3ff877f4c4c9af47}, uint128 = 0x3ff877f4c4c9af473fe830df02da4fee}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xaf47, 0xc4c9, 0x77f4, 0x3ff8, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaf47, 0xc4c9, 0x77f4, 0x3ff8, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4c9af47, 0x3ff877f4, 0x0, 0x0}, v2_double = {0x3ff877f4c4c9af47, 0x0}, v16_int8 = {0x47, 0xaf, 0xc9, 0xc4, 0xf4, 0x77, 0xf8, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xaf47, 0xc4c9, 0x77f4, 0x3ff8, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4c9af47, 0x3ff877f4, 0x0, 0x0}, v2_int64 = {0x3ff877f4c4c9af47, 0x0}, uint128 = 0x3ff877f4c4c9af47}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x18b26`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562d3c` and is now `0x555555562d41`. The instruction is 5 bytes long (`e8 63 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 98, line 152: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562d41 <main.main_World+74>:    jmp    0x555555562c30 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x18b26            101158                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c30     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562d41` and is now `0x555555562c30`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 98, line 103: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next>:    call   0x555555564f65 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5a0     140737488348576        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c35     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe600, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe600, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe600, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe600, 0x7ffff4dbeb48}, v16_int8 = {0x0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe600, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe600, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe600, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe600}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x18b26` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5a0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c30` and is now `0x555555562c35`. The instruction is 5 bytes long (`e8 30 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 98, line 104: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5a0     140737488348576        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c37     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c37`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 98, line 105: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c37 <main.main_Next+7>:    je     0x555555562d46 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5a0     140737488348576        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c3d     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c37` and is now `0x555555562c3d`. The instruction is 6 bytes long (`0f 84 09 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 98, line 106: `mov edi, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Next+13>:    mov    edi,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5a0     140737488348576        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c42     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It puts the number 263 (in hex `0x107`) into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x107`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`bf 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 98, line 107: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+18>:    call   0x555555562e16 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                    * r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c47     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe5a0` and is now `0x5555556e209c`. `r11` was `0x1` and is now `0x2`. `rip` was `0x555555562c42` and is now `0x555555562c47`. The instruction is 5 bytes long (`e8 cf 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 98, line 108: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c49     <main.main_Next+25>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c47` and is now `0x555555562c49`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 98, line 109: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Next+25>:    je     0x555555562c6f <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c6f     <main.main_Right>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c49` and is now `0x555555562c6f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 98, line 116: `mov edi, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c6f <main.main_Right>:    mov    edi,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c74     <main.main_Right+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It puts the number 262 (in hex `0x106`) into `edi`. That fills 4 bytes. Before, `edi` held 263 (in hex `0x107`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x107` and is now `0x106`. `rip` was `0x555555562c6f` and is now `0x555555562c74`. The instruction is 5 bytes long (`bf 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 98, line 117: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c74 <main.main_Right+5>:    call   0x555555562e16 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c79     <main.main_Right+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c74` and is now `0x555555562c79`. The instruction is 5 bytes long (`e8 9d 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 98, line 118: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c79 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c7b     <main.main_Right+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c79` and is now `0x555555562c7b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 98, line 119: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c7b <main.main_Right+12>:    je     0x555555562ca1 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562ca1     <main.main_Fly>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562ca1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 98, line 126: `mov edi, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca1 <main.main_Fly>:    mov    edi,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562ca6     <main.main_Fly+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It puts the number 265 (in hex `0x109`) into `edi`. That fills 4 bytes. Before, `edi` held 262 (in hex `0x106`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x106` and is now `0x109`. `rip` was `0x555555562ca1` and is now `0x555555562ca6`. The instruction is 5 bytes long (`bf 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 98, line 127: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562ca6 <main.main_Fly+5>:    call   0x555555562e16 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cab     <main.main_Fly+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562ca6` and is now `0x555555562cab`. The instruction is 5 bytes long (`e8 6b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 98, line 128: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562cab <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cad     <main.main_Fly+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cab` and is now `0x555555562cad`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 98, line 129: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cad <main.main_Fly+12>:    je     0x555555562cf7 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cf7     <main.main_World>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cad` and is now `0x555555562cf7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 98, line 141: `mov r10, [Sector_List+List.items]`

*load address of the rooms*

```text
(gdb) x/i $rip
=> 0x555555562cf7 <main.main_World>:    mov    r10,QWORD PTR [rip+0x18260a]        # 0x5555556e5308
(gdb) x/8xb 0x5555556e5308
0x5555556e5308:    0x50    0x72    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cfe     <main.main_World+7>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e5308
0x5555556e5308:    0x50    0x72    0x97    0x57    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5308`. It copies 8 bytes from the memory at `[Sector_List+List.items]` into `r10`. The number is `0x555557977250`. Before, `r10` held `0x5555556e209c`. That old number is gone now. The memory at `[Sector_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x5555556e209c` and is now `0x555557977250`. `rip` was `0x555555562cf7` and is now `0x555555562cfe`. The instruction is 7 bytes long (`4c 8b 15 0a 26 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5308`: `50 72 97 57 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555557977250`.

#### Step 61 of 98, line 142: `movss xmm0, [Door_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x555555562cfe <main.main_World+7>:    movss  xmm0,DWORD PTR [rip+0x17f369]        # 0x5555556e206f
(gdb) x/4xb 0x5555556e206f
0x5555556e206f:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d06     <main.main_World+15>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e206f
0x5555556e206f:    0x00    0x00    0x20    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e206f`. That is the place that we call `Door_Speed`. It copies one float, 4 bytes, from the memory at `[Door_Speed]` into `xmm0`. The number is 40. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562cfe` and is now `0x555555562d06`. The instruction is 8 bytes long (`f3 0f 10 05 69 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e206f` (`Door_Speed`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 62 of 98, line 143: `mulss xmm0, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x555555562d06 <main.main_World+15>:    mulss  xmm0,DWORD PTR [rip+0x32d2ea]        # 0x55555588fff8
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d0e     <main.main_World+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588fff8`. It calculates with the lowest float of each register: 40 × 0.01666667 = 0.6666667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562d06` and is now `0x555555562d0e`. The instruction is 8 bytes long (`f3 0f 59 05 ea d2 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588fff8`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 63 of 98, line 144: `addss xmm0, [r10+DOOR_ROOM*Sector_size+Sector.ceiling]`

*add the height*

```text
(gdb) x/i $rip
=> 0x555555562d0e <main.main_World+23>:    addss  xmm0,DWORD PTR [r10+0xac]
(gdb) x/4xb 0x5555579772fc
0x5555579772fc:    0xab    0xaa    0x2a    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d17     <main.main_World+32>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555579772fc
0x5555579772fc:    0xab    0xaa    0x2a    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3faaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3faaaaab, 0x0}, uint128 = 0x3faaaaab}
```

- **What:** First the processor works out the address. `r10` holds `0x555557977250`. It calculates `r10+0xac` and gets `0x5555579772fc`. It calculates with the lowest float of each register: 0.6666667 + 0.6666667 = 1.333333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562d0e` and is now `0x555555562d17`. The instruction is 9 bytes long (`f3 41 0f 58 82 ac 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555579772fc`: `ab aa 2a 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.6666667.

#### Step 64 of 98, line 145: `minss xmm0, [Highest]`

*no higher than that*

```text
(gdb) x/i $rip
=> 0x555555562d17 <main.main_World+32>:    minss  xmm0,DWORD PTR [rip+0x17f34c]        # 0x5555556e206b
(gdb) x/4xb 0x5555556e206b
0x5555556e206b:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d1f     <main.main_World+40>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e206b
0x5555556e206b:    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3faaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3faaaaab, 0x0}, uint128 = 0x3faaaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e206b`. That is the place that we call `Highest`. It compares 1.333333 and 120, and keeps the smaller one: 1.333333.
- **Registers:**  `rip` was `0x555555562d17` and is now `0x555555562d1f`. The instruction is 8 bytes long (`f3 0f 5d 05 4c f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e206b` (`Highest`): `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 65 of 98, line 146: `movss [r10+DOOR_ROOM*Sector_size+Sector.ceiling], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562d1f <main.main_World+40>:    movss  DWORD PTR [r10+0xac],xmm0
(gdb) x/4xb 0x5555579772fc
0x5555579772fc:    0xab    0xaa    0x2a    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d28     <main.main_World+49>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555579772fc
0x5555579772fc:    0xab    0xaa    0xaa    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3faaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3faaaaab, 0x0}, uint128 = 0x3faaaaab}
```

- **What:** First the processor works out the address. `r10` holds `0x555557977250`. It calculates `r10+0xac` and gets `0x5555579772fc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[r10+DOOR_ROOM*Sector_size+Sector.ceiling]`. The number is 1.333333.
- **Registers:**  `rip` was `0x555555562d1f` and is now `0x555555562d28`. The instruction is 9 bytes long (`f3 41 0f 11 82 ac 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555579772fc` were `ab aa 2a 3f` and are now `ab aa aa 3f`. The lowest byte stands first. As a float that is 1.333333.

#### Step 66 of 98, line 147: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562d28 <main.main_World+49>:    call   0x555555565c90 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d2d     <main.main_World+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562d28` and is now `0x555555562d2d`. The instruction is 5 bytes long (`e8 63 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 98, line 148: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562d2d <main.main_World+54>:    call   0x55555556608e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557977250     93825030124112         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d32     <main.main_World+59>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_double = {0x3f80003c, 0xc396004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x96, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_int64 = {0x3f80003c, 0xc396004600000000}, uint128 = 0xc396004600000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x8000000080000000, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x8000000080000000, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v8_half = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v4_float = {0x0, 0xbf80001e, 0x0, 0x4340002d}, v2_double = {0xbf80001e00000000, 0x4340002d00000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1e, 0x0, 0x80, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x2d, 0x0, 0x40, 0x43}, v8_int16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x2d, 0x4340}, v4_int32 = {0x0, 0xbf80001e, 0x0, 0x4340002d}, v2_int64 = {0xbf80001e00000000, 0x4340002d00000000}, uint128 = 0x4340002d00000000bf80001e00000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x2` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x1` and is now `0xb44`. `rdi` was `0x109` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x2` and is now `0x5555579562a0`. `rip` was `0x555555562d2d` and is now `0x555555562d32`. The instruction is 5 bytes long (`e8 5c 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 98, line 149: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562d32 <main.main_World+59>:    call   0x55555556671f <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ec8     93824996105928         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd388     93824996070280         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ec8     93824996105928         r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d37     <main.main_World+64>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f0d7a, 0x0, 0x0, 0x0}, v2_double = {0xbf7f0d7a, 0x0}, v16_int8 = {0x7a, 0xd, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f0d7a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f0d7a, 0x0}, uint128 = 0xbf7f0d7a}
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
- **Registers:**  `rax` was `0x3` and is now `0x555555905ec8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905ec8`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043450`. `r8` was `0xb44` and is now `0x5555580a4d10`. `r10` was `0x555557977250` and is now `0x5555558fd388`. `rip` was `0x555555562d32` and is now `0x555555562d37`. The instruction is 5 bytes long (`e8 e8 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 98, line 150: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562d37 <main.main_World+64>:    call   0x5555555660da <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d3c     <main.main_World+69>   gs_base 0x0                0
* r8  0xb44              2884                 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xc761, 0x12c, 0x0, 0x0, 0xfc00, 0xffff, 0x7800, 0xfffe}, v8_half = {0xc761, 0x12c, 0x0, 0x0, 0xfc00, 0xffff, 0x7800, 0xfffe}, v4_float = {0x12cc761, 0x0, 0xfffffc00, 0xfffe7800}, v2_double = {0x12cc761, 0xfffe7800fffffc00}, v16_int8 = {0x61, 0xc7, 0x2c, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfc, 0xff, 0xff, 0x0, 0x78, 0xfe, 0xff}, v8_int16 = {0xc761, 0x12c, 0x0, 0x0, 0xfc00, 0xffff, 0x7800, 0xfffe}, v4_int32 = {0x12cc761, 0x0, 0xfffffc00, 0xfffe7800}, v2_int64 = {0x12cc761, 0xfffe7800fffffc00}, uint128 = 0xfffe7800fffffc0000000000012cc761}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_double = {0x3f80003c, 0xc396004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x96, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_int64 = {0x3f80003c, 0xc396004600000000}, uint128 = 0xc396004600000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x12ccb80, 0x0, 0x0, 0x0}, v2_double = {0x12ccb80, 0x0}, v16_int8 = {0x80, 0xcb, 0x2c, 0x1, 0x0 <repeats 12 times>}, v8_int16 = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x12ccb80, 0x0, 0x0, 0x0}, v2_int64 = {0x12ccb80, 0x0}, uint128 = 0x12ccb80}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x200, 0x0, 0xff7c, 0xffff, 0x2080, 0x1e, 0xc33f, 0xffff}, v8_half = {0x200, 0x0, 0xff7c, 0xffff, 0x2080, 0x1e, 0xc33f, 0xffff}, v4_float = {0x200, 0xffffff7c, 0x1e2080, 0xffffc33f}, v2_double = {0xffffff7c00000200, 0xffffc33f001e2080}, v16_int8 = {0x0, 0x2, 0x0, 0x0, 0x7c, 0xff, 0xff, 0xff, 0x80, 0x20, 0x1e, 0x0, 0x3f, 0xc3, 0xff, 0xff}, v8_int16 = {0x200, 0x0, 0xff7c, 0xffff, 0x2080, 0x1e, 0xc33f, 0xffff}, v4_int32 = {0x200, 0xffffff7c, 0x1e2080, 0xffffc33f}, v2_int64 = {0xffffff7c00000200, 0xffffc33f001e2080}, uint128 = 0xffffc33f001e2080ffffff7c00000200}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x12ccb80, 0x0, 0x0, 0x0}, v2_double = {0x12ccb80, 0x0}, v16_int8 = {0x80, 0xcb, 0x2c, 0x1, 0x0 <repeats 12 times>}, v8_int16 = {0xcb80, 0x12c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x12ccb80, 0x0, 0x0, 0x0}, v2_int64 = {0x12ccb80, 0x0}, uint128 = 0x12ccb80}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ec8` and is now `0x3`. `rcx` was `0xff` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555905ec8` and is now `0x7ffff47a32cd`. `rsi` was `0x0` and is now `0xb44`. `rdi` was `0x555558043450` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d10` and is now `0xb44`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd388` and is now `0x7fffebddc1c8`. `rip` was `0x555555562d37` and is now `0x555555562d3c`. The instruction is 5 bytes long (`e8 9e 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 98, line 151: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562d3c <main.main_World+69>:    call   0x555555564fa4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x18b26            101158               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d41     <main.main_World+74>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7c8, 0xff26, 0xddf, 0x3fdf, 0xed62, 0x6cef, 0xe8f, 0x3fe1}, v8_half = {0x7c8, 0xff26, 0xddf, 0x3fdf, 0xed62, 0x6cef, 0xe8f, 0x3fe1}, v4_float = {0xff2607c8, 0x3fdf0ddf, 0x6cefed62, 0x3fe10e8f}, v2_double = {0x3fdf0ddfff2607c8, 0x3fe10e8f6cefed62}, v16_int8 = {0xc8, 0x7, 0x26, 0xff, 0xdf, 0xd, 0xdf, 0x3f, 0x62, 0xed, 0xef, 0x6c, 0x8f, 0xe, 0xe1, 0x3f}, v8_int16 = {0x7c8, 0xff26, 0xddf, 0x3fdf, 0xed62, 0x6cef, 0xe8f, 0x3fe1}, v4_int32 = {0xff2607c8, 0x3fdf0ddf, 0x6cefed62, 0x3fe10e8f}, v2_int64 = {0x3fdf0ddfff2607c8, 0x3fe10e8f6cefed62}, uint128 = 0x3fe10e8f6cefed623fdf0ddfff2607c8}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xed62, 0x6cef, 0xe8f, 0x3fe1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xed62, 0x6cef, 0xe8f, 0x3fe1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x6cefed62, 0x3fe10e8f, 0x0, 0x0}, v2_double = {0x3fe10e8f6cefed62, 0x0}, v16_int8 = {0x62, 0xed, 0xef, 0x6c, 0x8f, 0xe, 0xe1, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xed62, 0x6cef, 0xe8f, 0x3fe1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x6cefed62, 0x3fe10e8f, 0x0, 0x0}, v2_int64 = {0x3fe10e8f6cefed62, 0x0}, uint128 = 0x3fe10e8f6cefed62}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x18b26`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562d3c` and is now `0x555555562d41`. The instruction is 5 bytes long (`e8 63 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 98, line 152: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562d41 <main.main_World+74>:    jmp    0x555555562c30 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x18b26            101158                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c30     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562d41` and is now `0x555555562c30`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```bash
(gdb) tbreak *main+103
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+374
(gdb) continue
```

#### Step 72 of 98, line 154: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562d46 <main.main_Close>:    call   0x555555564fb2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562d4b
(gdb) continue
[LWP 101182 exited]
[LWP 101181 exited]
[LWP 101180 exited]
[LWP 101183 exited]
[LWP 101179 exited]
[LWP 101177 exited]
[LWP 101178 exited]
[LWP 101176 exited]
[LWP 101184 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a80     93824996248192         r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d4b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe55c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe55c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe55c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe55c, 0x0}, v16_int8 = {0x5c, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe55c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe55c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe55c, 0x0}, uint128 = 0x7fffffffe55c}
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
- **Registers:**  `rcx` was `0x18b26` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a80`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x65` and is now `0x0`. `rip` was `0x555555562d46` and is now `0x555555562d4b`. The instruction is 5 bytes long (`e8 67 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 98, line 156: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562d4b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562d4d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562d4b` and is now `0x555555562d4d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 98, line 157: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562d4d <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe788     0x7fffffffe788       * rip    0x555555562d51     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe788:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe798:    0x00007fffffffe8b8    0x00000001ffffe8c8
0x7fffffffe7a8:    0x0000555555562bd0    0x00007fffffffe7e0
0x7fffffffe7b8:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe780`. The processor calculates 0x7fffffffe780 + 8 = 0x7fffffffe788 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe780` and is now `0x7fffffffe788`. `rip` was `0x555555562d4d` and is now `0x555555562d51`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 75 of 98, line 158: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562d51 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
0x7fffffffe7c0:    0x0000000000000000    0x11075abd14855b96
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe788` and is now `0x7fffffffe790`. `rip` was `0x555555562d51` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe788`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+121
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 76 of 98, line 109: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Next+25>:    je     0x555555562c6f <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c4b     <main.main_Next+27>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c49` and is now `0x555555562c4b`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 98, line 110: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Next+27>:    movss  xmm0,DWORD PTR [rip+0x17f410]        # 0x5555556e2063
(gdb) x/4xb 0x5555556e2063
0x5555556e2063:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c53     <main.main_Next+35>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2063
0x5555556e2063:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2063`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c4b` and is now `0x555555562c53`. The instruction is 8 bytes long (`f3 0f 10 05 10 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2063` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 78 of 98, line 111: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Next+35>:    mulss  xmm0,DWORD PTR [rip+0x32d39d]        # 0x55555588fff8
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c5b     <main.main_Next+43>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588fff8`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c53` and is now `0x555555562c5b`. The instruction is 8 bytes long (`f3 0f 59 05 9d d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588fff8`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 79 of 98, line 112: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c5b <main.main_Next+43>:    movss  xmm1,DWORD PTR [rip+0x33a67d]        # 0x55555589d2e0
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c63     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2e0`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c5b` and is now `0x555555562c63`. The instruction is 8 bytes long (`f3 0f 10 0d 7d a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d2e0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 80 of 98, line 113: `addss xmm1, xmm0`

*turn to the left*

```text
(gdb) x/i $rip
=> 0x555555562c63 <main.main_Next+51>:    addss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c67     <main.main_Next+55>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** It calculates with the lowest float of each register: 0 + 1.5 = 1.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c63` and is now `0x555555562c67`. The instruction is 4 bytes long (`f3 0f 58 c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 98, line 114: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Next+55>:    movss  DWORD PTR [rip+0x33a671],xmm1        # 0x55555589d2e0
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c6f     <main.main_Right>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x01    0x00    0xc0    0x3f
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2e0`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 1.5.
- **Registers:**  `rip` was `0x555555562c67` and is now `0x555555562c6f`. The instruction is 8 bytes long (`f3 0f 11 0d 71 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2e0` were `00 00 00 00` and are now `01 00 c0 3f`. The lowest byte stands first. As a float that is 1.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+171
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 82 of 98, line 119: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c7b <main.main_Right+12>:    je     0x555555562ca1 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c7d     <main.main_Right+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562c7d`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 98, line 120: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Right+14>:    movss  xmm0,DWORD PTR [rip+0x17f3de]        # 0x5555556e2063
(gdb) x/4xb 0x5555556e2063
0x5555556e2063:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c85     <main.main_Right+22>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2063
0x5555556e2063:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2063`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c7d` and is now `0x555555562c85`. The instruction is 8 bytes long (`f3 0f 10 05 de f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2063` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 84 of 98, line 121: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x555555562c85 <main.main_Right+22>:    mulss  xmm0,DWORD PTR [rip+0x32d36b]        # 0x55555588fff8
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c8d     <main.main_Right+30>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588fff8`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c85` and is now `0x555555562c8d`. The instruction is 8 bytes long (`f3 0f 59 05 6b d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588fff8`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 85 of 98, line 122: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c8d <main.main_Right+30>:    movss  xmm1,DWORD PTR [rip+0x33a64b]        # 0x55555589d2e0
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c95     <main.main_Right+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2e0`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c8d` and is now `0x555555562c95`. The instruction is 8 bytes long (`f3 0f 10 0d 4b a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d2e0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 86 of 98, line 123: `subss xmm1, xmm0`

*turn to the right*

```text
(gdb) x/i $rip
=> 0x555555562c95 <main.main_Right+38>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c99     <main.main_Right+42>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbfc00001, 0x0, 0x0, 0x0}, v2_double = {0xbfc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbfc00001, 0x0, 0x0, 0x0}, v2_int64 = {0xbfc00001, 0x0}, uint128 = 0xbfc00001}
```

- **What:** It calculates with the lowest float of each register: 0 − 1.5 = -1.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c95` and is now `0x555555562c99`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 98, line 124: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562c99 <main.main_Right+42>:    movss  DWORD PTR [rip+0x33a63f],xmm1        # 0x55555589d2e0
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562ca1     <main.main_Fly>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2e0
0x55555589d2e0:    0x01    0x00    0xc0    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbfc00001, 0x0, 0x0, 0x0}, v2_double = {0xbfc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbfc00001, 0x0, 0x0, 0x0}, v2_int64 = {0xbfc00001, 0x0}, uint128 = 0xbfc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2e0`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is -1.5.
- **Registers:**  `rip` was `0x555555562c99` and is now `0x555555562ca1`. The instruction is 8 bytes long (`f3 0f 11 0d 3f a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2e0` were `00 00 00 00` and are now `01 00 c0 bf`. The lowest byte stands first. As a float that is -1.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+221
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 88 of 98, line 129: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cad <main.main_Fly+12>:    je     0x555555562cf7 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562caf     <main.main_Fly+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562cad` and is now `0x555555562caf`. The instruction is 2 bytes long (`74 48`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 98, line 130: `movss xmm2, [Fly_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x555555562caf <main.main_Fly+14>:    movss  xmm2,DWORD PTR [rip+0x17f3b0]        # 0x5555556e2067
(gdb) x/4xb 0x5555556e2067
0x5555556e2067:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cb7     <main.main_Fly+22>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2067
0x5555556e2067:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2067`. That is the place that we call `Fly_Speed`. It copies one float, 4 bytes, from the memory at `[Fly_Speed]` into `xmm2`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562caf` and is now `0x555555562cb7`. The instruction is 8 bytes long (`f3 0f 10 15 b0 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2067` (`Fly_Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 90 of 98, line 131: `mulss xmm2, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x555555562cb7 <main.main_Fly+22>:    mulss  xmm2,DWORD PTR [rip+0x32d339]        # 0x55555588fff8
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cbf     <main.main_Fly+30>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588fff8
0x55555588fff8:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588fff8`. It calculates with the lowest float of each register: 200 × 0.01666667 = 3.333333. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562cb7` and is now `0x555555562cbf`. The instruction is 8 bytes long (`f3 0f 59 15 39 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588fff8`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 91 of 98, line 132: `movss xmm0, [To_Front]`

*X of the arrow*

```text
(gdb) x/i $rip
=> 0x555555562cbf <main.main_Fly+30>:    movss  xmm0,DWORD PTR [rip+0x33a639]        # 0x55555589d300
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cc7     <main.main_Fly+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d300`. It copies one float, 4 bytes, from the memory at `[To_Front]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562cbf` and is now `0x555555562cc7`. The instruction is 8 bytes long (`f3 0f 10 05 39 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d300`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 92 of 98, line 133: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Fly+38>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562ccb     <main.main_Fly+42>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562cc7` and is now `0x555555562ccb`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 98, line 134: `addss xmm0, [Eye]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x555555562ccb <main.main_Fly+42>:    addss  xmm0,DWORD PTR [rip+0x33a601]        # 0x55555589d2d4
(gdb) x/4xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cd3     <main.main_Fly+50>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x96    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43960000, 0x0, 0x0, 0x0}, v2_double = {0x43960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43960000, 0x0, 0x0, 0x0}, v2_int64 = {0x43960000, 0x0}, uint128 = 0x43960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d4`. It calculates with the lowest float of each register: 0 + 300 = 300. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562ccb` and is now `0x555555562cd3`. The instruction is 8 bytes long (`f3 0f 58 05 01 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d2d4`: `00 00 96 43`. The lowest byte stands first. Reading does not change them. As a float that is 300.

#### Step 94 of 98, line 135: `movss [Eye], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562cd3 <main.main_Fly+50>:    movss  DWORD PTR [rip+0x33a5f9],xmm0        # 0x55555589d2d4
(gdb) x/4xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cdb     <main.main_Fly+58>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x96    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43960000, 0x0, 0x0, 0x0}, v2_double = {0x43960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43960000, 0x0, 0x0, 0x0}, v2_int64 = {0x43960000, 0x0}, uint128 = 0x43960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is 300.
- **Registers:**  `rip` was `0x555555562cd3` and is now `0x555555562cdb`. The instruction is 8 bytes long (`f3 0f 11 05 f9 a5 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x55555589d2d4`: `00 00 96 43`. The same bytes stood there before, so nothing looks different.

#### Step 95 of 98, line 136: `movss xmm0, [To_Front+4]`

*Y of the arrow*

```text
(gdb) x/i $rip
=> 0x555555562cdb <main.main_Fly+58>:    movss  xmm0,DWORD PTR [rip+0x33a621]        # 0x55555589d304
(gdb) x/4xb 0x55555589d304
0x55555589d304:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562ce3     <main.main_Fly+66>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d304
0x55555589d304:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d304`. It copies one float, 4 bytes, from the memory at `[To_Front+4]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562cdb` and is now `0x555555562ce3`. The instruction is 8 bytes long (`f3 0f 10 05 21 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d304`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 96 of 98, line 137: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x555555562ce3 <main.main_Fly+66>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562ce7     <main.main_Fly+70>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562ce3` and is now `0x555555562ce7`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 98, line 138: `addss xmm0, [Eye+4]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x555555562ce7 <main.main_Fly+70>:    addss  xmm0,DWORD PTR [rip+0x33a5e9]        # 0x55555589d2d8
(gdb) x/4xb 0x55555589d2d8
0x55555589d2d8:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cef     <main.main_Fly+78>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2d8
0x55555589d2d8:    0x00    0x00    0x40    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d8`. It calculates with the lowest float of each register: 0 + 192 = 192. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562ce7` and is now `0x555555562cef`. The instruction is 8 bytes long (`f3 0f 58 05 e9 a5 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d2d8`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 98 of 98, line 139: `movss [Eye+4], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562cef <main.main_Fly+78>:    movss  DWORD PTR [rip+0x33a5e1],xmm0        # 0x55555589d2d8
(gdb) x/4xb 0x55555589d2d8
0x55555589d2d8:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562cf7     <main.main_World>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2d8
0x55555589d2d8:    0x00    0x00    0x40    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is 192.
- **Registers:**  `rip` was `0x555555562cef` and is now `0x555555562cf7`. The instruction is 8 bytes long (`f3 0f 11 05 e1 a5 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x55555589d2d8`: `00 00 40 43`. The same bytes stood there before, so nothing looks different.

---

## `walls.asm`: the source code

```nasm
;
; FILE: walls.asm
;
; DESCRIPTION:
; All walls of the map, with their pictures.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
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
  db        "Walls", 0                                          ; title of the window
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
; @brief   Flies through a map with walls.
;
; @details There are no floors yet. That is the next chapter.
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
| 18       | `extern Draw_Walls`                                       | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 19       | `extern Eye`                                              | `Eye` is not in this file. The linker finds it in a library. |
| 20       | `extern Eye_Angle`                                        | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyDown`                                        | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 22       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Pictures`                                    | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 25       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 27       | `extern Set_View`                                         | `Set_View` is not in this file. The linker finds it in another file. |
| 28       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 29       | `extern Start_View`                                       | `Start_View` is not in this file. The linker finds it in another file. |
| 30       | `extern Step`                                             | `Step` is not in this file. The linker finds it in a library. |
| 31       | `extern Stop_View`                                        | `Stop_View` is not in this file. The linker finds it in another file. |
| 32       | `extern To_Front`                                         | `To_Front` is not in this file. The linker finds it in a library. |
| 34       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 36       | `KEY_RIGHT equ 262`                                       | It gives a number a name: `KEY_RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `KEY_LEFT equ 263`                                        | It gives a number a name: `KEY_LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `KEY_UP equ 265`                                          | It gives a number a name: `KEY_UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 44       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 45       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 46       | `db "Walls", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 47       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 48       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 50       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 52       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 54       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `Start_Eye:`                                              | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 56       | `dd 600.0, 60.0, 56.0`                                    | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 57       | `dd 35.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 58       | `Turn_Speed:`                                             | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 59       | `dd 90.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `Fly_Speed:`                                              | A name for the memory that follows. In the code, `Fly_Speed` is the address of its first byte, and `[Fly_Speed]` is what lies there. |
| 61       | `dd 200.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 67       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 77       | `main:`                                                   | The function `main` begins here. What it does: Flies through a map with walls. |
| 78       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 79       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 80       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 82       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 84       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 86       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 88       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 89       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 91       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 92       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 93       | `call Load_Pictures`                                      | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 94       | `movups xmm0, [Start_Eye]`                                | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 95       | `movups [Eye], xmm0`                                      | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 96       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 97       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 98       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 99       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 100      | `mov edi, KEY_LEFT`                                       | It puts the number `KEY_LEFT` (that is 263) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 101      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 102      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 103      | `jz .main_Right`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Right`. If no, it simply goes on with the next line. |
| 104      | `movss xmm0, [Turn_Speed]`                                | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 105      | `mulss xmm0, [Step]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 106      | `movss xmm1, [Eye_Angle]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 107      | `addss xmm1, xmm0`                                        | It adds the number in `xmm0` to `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 108      | `movss [Eye_Angle], xmm1`                                 | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 109      | `.main_Right:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Right`. |
| 110      | `mov edi, KEY_RIGHT`                                      | It puts the number `KEY_RIGHT` (that is 262) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 111      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 112      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 113      | `jz .main_Fly`                                            | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fly`. If no, it simply goes on with the next line. |
| 114      | `movss xmm0, [Turn_Speed]`                                | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 115      | `mulss xmm0, [Step]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 116      | `movss xmm1, [Eye_Angle]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 117      | `subss xmm1, xmm0`                                        | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 118      | `movss [Eye_Angle], xmm1`                                 | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 119      | `.main_Fly:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fly`. |
| 120      | `mov edi, KEY_UP`                                         | It puts the number `KEY_UP` (that is 265) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 121      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 122      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 123      | `jz .main_World`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_World`. If no, it simply goes on with the next line. |
| 124      | `movss xmm2, [Fly_Speed]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Fly_Speed` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 125      | `mulss xmm2, [Step]`                                      | It multiplies `xmm2` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm2`. No flag changes. |
| 126      | `movss xmm0, [To_Front]`                                  | It reads a float (4 bytes) from the memory at the place that is called `To_Front` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 127      | `mulss xmm0, xmm2`                                        | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 128      | `addss xmm0, [Eye]`                                       | It adds the number in memory at the place that is called `Eye` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 129      | `movss [Eye], xmm0`                                       | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 130      | `movss xmm0, [To_Front+4]`                                | It reads a float (4 bytes) from the memory at the address of `To_Front` plus 4 into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 131      | `mulss xmm0, xmm2`                                        | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 132      | `addss xmm0, [Eye+4]`                                     | It adds the number in memory at the address of `Eye` plus 4 to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 133      | `movss [Eye+4], xmm0`                                     | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 134      | `.main_World:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_World`. |
| 135      | `call Set_View`                                           | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 136      | `call Start_View`                                         | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 137      | `call Draw_Walls`                                         | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 138      | `call Stop_View`                                          | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 139      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 140      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 141      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 142      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 143      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 144      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 145      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 146      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 152      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `walls` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK082
$ ../engine/build.sh walls
Built: walls
$ gdb -q ./walls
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
$ ./step.sh 82 walls
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 89, line 79: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe8e8     140737488349416        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x7fffffffe8d8     140737488349400        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bd4     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe7a8`. The processor calculates 0x7fffffffe7a8 − 8 = 0x7fffffffe7a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7a8` and is now `0x7fffffffe7a0`. `rip` was `0x555555562bd0` and is now `0x555555562bd4`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 89, line 80: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd4 <main+4>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe8e8     140737488349416        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x7fffffffe8d8     140737488349400        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bdb     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 89, line 81: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555564f10 <Open_Screen>
(gdb) nexti
[New LWP 101161]
[New LWP 101162]
[New LWP 101164]
[New LWP 101165]
[New LWP 101166]
[New LWP 101167]
[New LWP 101168]
[New LWP 101169]
[New LWP 101170]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe8e8` and is now `0x71c18690`. `rsi` was `0x7fffffffe8d8` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 30 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 89, line 82: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    lea    rdi,[rip+0x17f42f]        # 0x5555556e2016
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be7     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2016` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2016`. `rip` was `0x555555562be0` and is now `0x555555562be7`. The instruction is 7 bytes long (`48 8d 3d 2f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 89, line 83: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main+23>:    call   0x555555566199 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0xd84c07aea8116599 -2860903216561691239   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffceb03431     140736661042225        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2016` and is now `0x7fffceb03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0xd84c07aea8116599`. `r11` was `0x206` and is now `0x0`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 ad 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 89, line 84: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bec <main+28>:    lea    rdi,[rip+0x17f439]        # 0x5555556e202c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xd84c07aea8116599 -2860903216561691239   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202c     93824993861676         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf3     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202c` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffceb03431` and is now `0x5555556e202c`. `rip` was `0x555555562bec` and is now `0x555555562bf3`. The instruction is 7 bytes long (`48 8d 3d 39 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 89, line 85: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main+35>:    call   0x555555566199 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xd84c07aea8116599 -2860903216561691239   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbffff8e4     140736414611684        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 89, line 86: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e203d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xd84c07aea8116599 -2860903216561691239   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e203d     93824993861693         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bff     <main+47>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e203d` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x7fffbffff8e4` and is now `0x5555556e203d`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 89, line 87: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562bff <main+47>:    call   0x555555566199 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xd84c07aea8116599 -2860903216561691239   cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b738     93825030076216         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c04     <main+52>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e203d` and is now `0x55555796b738`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 95 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 89, line 88: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main+52>:    call   0x5555555647c0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xd84c07aea8116599 -2860903216561691239   cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffcd83313c     140736641315132        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787bc4     93824994540484         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <main+57>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b738` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffcd83313c`. `r11` was `0x0` and is now `0x555555787bc4`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 b7 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 89, line 89: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main+57>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e204e
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xd84c07aea8116599 -2860903216561691239   cs     0x33               51
  rbx 0x0                0                      r10 0x7fffcd83313c     140736641315132        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787bc4     93824994540484         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e204e     93824993861710         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c10     <main+64>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e204e` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x5555556e204e`. `rip` was `0x555555562c09` and is now `0x555555562c10`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 89, line 90: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main+64>:    call   0x55555556471b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555557f6a490     93825036362896         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969974     93825030068596         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c15     <main+69>           gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a490`. `rdi` was `0x5555556e204e` and is now `0x555557969974`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0xd84c07aea8116599` and is now `0x7ffff7c12ac8`. `r10` was `0x7fffcd83313c` and is now `0xa`. `r11` was `0x555555787bc4` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c10` and is now `0x555555562c15`. The instruction is 5 bytes long (`e8 06 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 89, line 91: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555557f6a490     93825036362896         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969974     93825030068596         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c17     <main+71>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c15` and is now `0x555555562c17`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 89, line 92: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main+71>:    je     0x555555562d15 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555557f6a490     93825036362896         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969974     93825030068596         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c1d     <main+77>           gs_base 0x0                0
  r8  0x502010           5251088                eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1d`. The instruction is 6 bytes long (`0f 84 f8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 89, line 93: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x555555562c1d <main+77>:    call   0x555555564be9 <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x55555588814c     93824995590476         ss     0x2b               43
* rcx 0x80               128                  * r11 0x555555887fcc     93824995590092         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x5555555649f8     93824992299512         r13 0x1                1                      fs     0x0                0
* rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c22     <main+82>           gs_base 0x0                0
* r8  0x80               128                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x55555592f0d0` and is now `0x80`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a490` and is now `0x5555555649f8`. `rdi` was `0x555557969974` and is now `0x323041484345544f`. `r8` was `0x502010` and is now `0x80`. `r9` was `0x7ffff7c12ac8` and is now `0x5555556ad660`. `r10` was `0xa` and is now `0x55555588814c`. `r11` was `0x7ffff7c12ac0` and is now `0x555555887fcc`. `rip` was `0x555555562c1d` and is now `0x555555562c22`. The instruction is 5 bytes long (`e8 c7 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 89, line 94: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main+82>:    movups xmm0,XMMWORD PTR [rip+0x17f42b]        # 0x5555556e2054
(gdb) x/16xb 0x5555556e2054
0x5555556e2054:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x5555556e205c:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x55555588814c     93824995590476         ss     0x2b               43
  rcx 0x80               128                    r11 0x555555887fcc     93824995590092         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x5555555649f8     93824992299512         r13 0x1                1                      fs     0x0                0
  rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c29     <main+89>           gs_base 0x0                0
  r8  0x80               128                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/16xb 0x5555556e2054
0x5555556e2054:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x5555556e205c:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2054`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c29`. The instruction is 7 bytes long (`0f 10 05 2b f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2054` (`Start_Eye`): `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first. Reading does not change them.

#### Step 17 of 89, line 95: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main+89>:    movups XMMWORD PTR [rip+0x33a6a4],xmm0        # 0x55555589d2d4
(gdb) x/16xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x55555589d2dc:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x55555588814c     93824995590476         ss     0x2b               43
  rcx 0x80               128                    r11 0x555555887fcc     93824995590092         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x5555555649f8     93824992299512         r13 0x1                1                      fs     0x0                0
  rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c30     <main.main_Next>    gs_base 0x0                0
  r8  0x80               128                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/16xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x55555589d2dc:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d4`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x555555562c29` and is now `0x555555562c30`. The instruction is 7 bytes long (`0f 11 05 a4 a6 33 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2d4` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first.

#### Step 18 of 89, line 97: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next>:    call   0x555555564f35 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c35     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe620, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe620, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe620, 0x7ffff4dbe82f}, v16_int8 = {0x20, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe620, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe620, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe620}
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
- **Registers:**  `rax` was `0xc` and is now `0x1`. `rcx` was `0x80` and is now `0x2`. `rsi` was `0x5555555649f8` and is now `0x1`. `rdi` was `0x323041484345544f` and is now `0x7fffebd4d3ac`. `r8` was `0x80` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x55555588814c` and is now `0x7fffffffe5c0`. `r11` was `0x555555887fcc` and is now `0x1`. `rip` was `0x555555562c30` and is now `0x555555562c35`. The instruction is 5 bytes long (`e8 00 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 89, line 98: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c37     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c37`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 89, line 99: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c37 <main.main_Next+7>:    je     0x555555562d15 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c3d     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c37` and is now `0x555555562c3d`. The instruction is 6 bytes long (`0f 84 d8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 89, line 100: `mov edi, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Next+13>:    mov    edi,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c42     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 263 (in hex `0x107`) into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x107`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`bf 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 89, line 101: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+18>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c47     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe5c0` and is now `0x5555556e2094`. `rip` was `0x555555562c42` and is now `0x555555562c47`. The instruction is 5 bytes long (`e8 9f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 89, line 102: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c49     <main.main_Next+25>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c47` and is now `0x555555562c49`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 89, line 103: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Next+25>:    je     0x555555562c6f <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6f     <main.main_Right>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c49` and is now `0x555555562c6f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 89, line 110: `mov edi, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c6f <main.main_Right>:    mov    edi,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c74     <main.main_Right+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 262 (in hex `0x106`) into `edi`. That fills 4 bytes. Before, `edi` held 263 (in hex `0x107`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x107` and is now `0x106`. `rip` was `0x555555562c6f` and is now `0x555555562c74`. The instruction is 5 bytes long (`bf 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 89, line 111: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c74 <main.main_Right+5>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c79     <main.main_Right+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c74` and is now `0x555555562c79`. The instruction is 5 bytes long (`e8 6d 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 89, line 112: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c79 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c7b     <main.main_Right+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c79` and is now `0x555555562c7b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 89, line 113: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c7b <main.main_Right+12>:    je     0x555555562ca1 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca1     <main.main_Fly>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562ca1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 89, line 120: `mov edi, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca1 <main.main_Fly>:    mov    edi,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca6     <main.main_Fly+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 265 (in hex `0x109`) into `edi`. That fills 4 bytes. Before, `edi` held 262 (in hex `0x106`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x106` and is now `0x109`. `rip` was `0x555555562ca1` and is now `0x555555562ca6`. The instruction is 5 bytes long (`bf 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 89, line 121: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562ca6 <main.main_Fly+5>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cab     <main.main_Fly+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562ca6` and is now `0x555555562cab`. The instruction is 5 bytes long (`e8 3b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 89, line 122: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562cab <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cad     <main.main_Fly+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cab` and is now `0x555555562cad`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 89, line 123: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cad <main.main_Fly+12>:    je     0x555555562cf7 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cf7     <main.main_World>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cad` and is now `0x555555562cf7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 89, line 135: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562cf7 <main.main_World>:    call   0x555555565c60 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cfc     <main.main_World+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562cf7` and is now `0x555555562cfc`. The instruction is 5 bytes long (`e8 64 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 89, line 136: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562cfc <main.main_World+5>:    call   0x55555556605e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579560e0     93825029988576         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562d01     <main.main_World+10>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x2` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x1` and is now `0xb44`. `rdi` was `0x109` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x5555579560e0`. `rip` was `0x555555562cfc` and is now `0x555555562d01`. The instruction is 5 bytes long (`e8 5d 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 89, line 137: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562d01 <main.main_World+10>:    call   0x5555555666ef <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ec8     93824996105928         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd388     93824996070280         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579560e0     93825029988576         ds     0x0                0
* rdx 0x555555905ec8     93824996105928         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562d06     <main.main_World+15>   gs_base 0x0                0
* r8  0x5555580a4cd0     93825037651152       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x3` and is now `0x555555905ec8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905ec8`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043410`. `r8` was `0xb44` and is now `0x5555580a4cd0`. `r10` was `0x5555556e2094` and is now `0x5555558fd388`. `rip` was `0x555555562d01` and is now `0x555555562d06`. The instruction is 5 bytes long (`e8 e9 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 89, line 138: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562d06 <main.main_World+15>:    call   0x5555555660aa <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579560e0     93825029988576         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562d0b     <main.main_World+20>   gs_base 0x0                0
* r8  0xb44              2884                 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x98ce, 0xb6a8, 0xffff, 0xffff, 0xdf00, 0xffcc, 0x8700, 0x47}, v8_half = {0x98ce, 0xb6a8, 0xffff, 0xffff, 0xdf00, 0xffcc, 0x8700, 0x47}, v4_float = {0xb6a898ce, 0xffffffff, 0xffccdf00, 0x478700}, v2_double = {0xffffffffb6a898ce, 0x478700ffccdf00}, v16_int8 = {0xce, 0x98, 0xa8, 0xb6, 0xff, 0xff, 0xff, 0xff, 0x0, 0xdf, 0xcc, 0xff, 0x0, 0x87, 0x47, 0x0}, v8_int16 = {0x98ce, 0xb6a8, 0xffff, 0xffff, 0xdf00, 0xffcc, 0x8700, 0x47}, v4_int32 = {0xb6a898ce, 0xffffffff, 0xffccdf00, 0x478700}, v2_int64 = {0xffffffffb6a898ce, 0x478700ffccdf00}, uint128 = 0x478700ffccdf00ffffffffb6a898ce}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xa076, 0xc91d, 0x20d8, 0x1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa076, 0xc91d, 0x20d8, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc91da076, 0x120d8, 0x0, 0x0}, v2_double = {0x120d8c91da076, 0x0}, v16_int8 = {0x76, 0xa0, 0x1d, 0xc9, 0xd8, 0x20, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xa076, 0xc91d, 0x20d8, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc91da076, 0x120d8, 0x0, 0x0}, v2_int64 = {0x120d8c91da076, 0x0}, uint128 = 0x120d8c91da076}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xdaef, 0xdf41, 0xa3f0, 0x0, 0x8dcd, 0x210d, 0x0, 0x0}, v8_half = {0xdaef, 0xdf41, 0xa3f0, 0x0, 0x8dcd, 0x210d, 0x0, 0x0}, v4_float = {0xdf41daef, 0xa3f0, 0x210d8dcd, 0x0}, v2_double = {0xa3f0df41daef, 0x210d8dcd}, v16_int8 = {0xef, 0xda, 0x41, 0xdf, 0xf0, 0xa3, 0x0, 0x0, 0xcd, 0x8d, 0xd, 0x21, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xdaef, 0xdf41, 0xa3f0, 0x0, 0x8dcd, 0x210d, 0x0, 0x0}, v4_int32 = {0xdf41daef, 0xa3f0, 0x210d8dcd, 0x0}, v2_int64 = {0xa3f0df41daef, 0x210d8dcd}, uint128 = 0x210d8dcd0000a3f0df41daef}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0xdf00, 0xffcc, 0x8400, 0xffff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdf00, 0xffcc, 0x8400, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffccdf00, 0xffff8400, 0x0, 0x0}, v2_double = {0xffff8400ffccdf00, 0x0}, v16_int8 = {0x0, 0xdf, 0xcc, 0xff, 0x0, 0x84, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xdf00, 0xffcc, 0x8400, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffccdf00, 0xffff8400, 0x0, 0x0}, v2_int64 = {0xffff8400ffccdf00, 0x0}, uint128 = 0xffff8400ffccdf00}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xa076, 0xc91d, 0xc46e, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa076, 0xc91d, 0xc46e, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc91da076, 0xc46e, 0x0, 0x0}, v2_double = {0xc46ec91da076, 0x0}, v16_int8 = {0x76, 0xa0, 0x1d, 0xc9, 0x6e, 0xc4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xa076, 0xc91d, 0xc46e, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc91da076, 0xc46e, 0x0, 0x0}, v2_int64 = {0xc46ec91da076, 0x0}, uint128 = 0xc46ec91da076}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x3ca8, 0xffd3, 0x5c69, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3ca8, 0xffd3, 0x5c69, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffd33ca8, 0x5c69, 0x0, 0x0}, v2_double = {0x5c69ffd33ca8, 0x0}, v16_int8 = {0xa8, 0x3c, 0xd3, 0xff, 0x69, 0x5c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3ca8, 0xffd3, 0x5c69, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffd33ca8, 0x5c69, 0x0, 0x0}, v2_int64 = {0x5c69ffd33ca8, 0x0}, uint128 = 0x5c69ffd33ca8}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0xa3f1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xa3f1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xa3f1, 0x0, 0x0}, v2_double = {0xa3f100000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xf1, 0xa3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xa3f1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xa3f1, 0x0, 0x0}, v2_int64 = {0xa3f100000000, 0x0}, uint128 = 0xa3f100000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ec8` and is now `0x3`. `rcx` was `0xff` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555905ec8` and is now `0x7ffff47a32cd`. `rsi` was `0x0` and is now `0xb44`. `rdi` was `0x555558043410` and is now `0x7fffebd32010`. `r8` was `0x5555580a4cd0` and is now `0xb44`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd388` and is now `0x7fffebddc1c8`. `rip` was `0x555555562d06` and is now `0x555555562d0b`. The instruction is 5 bytes long (`e8 9f 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 89, line 139: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562d0b <main.main_World+20>:    call   0x555555564f74 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x18b20            101152               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562d10     <main.main_World+25>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x9b00, 0x5fcd, 0xd3f8, 0x3fda, 0x48b0, 0x8a28, 0xce4b, 0x3ff3}, v8_half = {0x9b00, 0x5fcd, 0xd3f8, 0x3fda, 0x48b0, 0x8a28, 0xce4b, 0x3ff3}, v4_float = {0x5fcd9b00, 0x3fdad3f8, 0x8a2848b0, 0x3ff3ce4b}, v2_double = {0x3fdad3f85fcd9b00, 0x3ff3ce4b8a2848b0}, v16_int8 = {0x0, 0x9b, 0xcd, 0x5f, 0xf8, 0xd3, 0xda, 0x3f, 0xb0, 0x48, 0x28, 0x8a, 0x4b, 0xce, 0xf3, 0x3f}, v8_int16 = {0x9b00, 0x5fcd, 0xd3f8, 0x3fda, 0x48b0, 0x8a28, 0xce4b, 0x3ff3}, v4_int32 = {0x5fcd9b00, 0x3fdad3f8, 0x8a2848b0, 0x3ff3ce4b}, v2_int64 = {0x3fdad3f85fcd9b00, 0x3ff3ce4b8a2848b0}, uint128 = 0x3ff3ce4b8a2848b03fdad3f85fcd9b00}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x48b0, 0x8a28, 0xce4b, 0x3ff3, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x48b0, 0x8a28, 0xce4b, 0x3ff3, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x8a2848b0, 0x3ff3ce4b, 0x0, 0x0}, v2_double = {0x3ff3ce4b8a2848b0, 0x0}, v16_int8 = {0xb0, 0x48, 0x28, 0x8a, 0x4b, 0xce, 0xf3, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x48b0, 0x8a28, 0xce4b, 0x3ff3, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x8a2848b0, 0x3ff3ce4b, 0x0, 0x0}, v2_int64 = {0x3ff3ce4b8a2848b0, 0x0}, uint128 = 0x3ff3ce4b8a2848b0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x18b20`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579560e0` and is now `0x7ffff7d00740`. `rip` was `0x555555562d0b` and is now `0x555555562d10`. The instruction is 5 bytes long (`e8 64 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 89, line 140: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562d10 <main.main_World+25>:    jmp    0x555555562c30 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x18b20            101152                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c30     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562d10` and is now `0x555555562c30`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 89, line 97: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next>:    call   0x555555564f35 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c35     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe620, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe620, 0x7ffff4dbeb48}, v16_int8 = {0x20, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe620, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe620, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe620}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x18b20` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5c0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c30` and is now `0x555555562c35`. The instruction is 5 bytes long (`e8 00 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 89, line 98: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c37     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c37`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 89, line 99: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c37 <main.main_Next+7>:    je     0x555555562d15 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c3d     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c37` and is now `0x555555562c3d`. The instruction is 6 bytes long (`0f 84 d8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 89, line 100: `mov edi, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Next+13>:    mov    edi,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c42     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 263 (in hex `0x107`) into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x107`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`bf 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 89, line 101: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+18>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                    * r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c47     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe5c0` and is now `0x5555556e2094`. `r11` was `0x1` and is now `0x2`. `rip` was `0x555555562c42` and is now `0x555555562c47`. The instruction is 5 bytes long (`e8 9f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 89, line 102: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c49     <main.main_Next+25>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c47` and is now `0x555555562c49`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 89, line 103: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Next+25>:    je     0x555555562c6f <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6f     <main.main_Right>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c49` and is now `0x555555562c6f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 89, line 110: `mov edi, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c6f <main.main_Right>:    mov    edi,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c74     <main.main_Right+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 262 (in hex `0x106`) into `edi`. That fills 4 bytes. Before, `edi` held 263 (in hex `0x107`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x107` and is now `0x106`. `rip` was `0x555555562c6f` and is now `0x555555562c74`. The instruction is 5 bytes long (`bf 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 89, line 111: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c74 <main.main_Right+5>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c79     <main.main_Right+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c74` and is now `0x555555562c79`. The instruction is 5 bytes long (`e8 6d 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 89, line 112: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c79 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c7b     <main.main_Right+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c79` and is now `0x555555562c7b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 89, line 113: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c7b <main.main_Right+12>:    je     0x555555562ca1 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x106              262                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca1     <main.main_Fly>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562ca1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 89, line 120: `mov edi, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca1 <main.main_Fly>:    mov    edi,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca6     <main.main_Fly+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 265 (in hex `0x109`) into `edi`. That fills 4 bytes. Before, `edi` held 262 (in hex `0x106`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x106` and is now `0x109`. `rip` was `0x555555562ca1` and is now `0x555555562ca6`. The instruction is 5 bytes long (`bf 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 89, line 121: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562ca6 <main.main_Fly+5>:    call   0x555555562de6 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cab     <main.main_Fly+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562ca6` and is now `0x555555562cab`. The instruction is 5 bytes long (`e8 3b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 89, line 122: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562cab <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cad     <main.main_Fly+12>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cab` and is now `0x555555562cad`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 89, line 123: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cad <main.main_Fly+12>:    je     0x555555562cf7 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cf7     <main.main_World>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cad` and is now `0x555555562cf7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 89, line 135: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562cf7 <main.main_World>:    call   0x555555565c60 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cfc     <main.main_World+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562cf7` and is now `0x555555562cfc`. The instruction is 5 bytes long (`e8 64 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 89, line 136: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562cfc <main.main_World+5>:    call   0x55555556605e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579560e0     93825029988576         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562d01     <main.main_World+10>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x2` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x1` and is now `0xb44`. `rdi` was `0x109` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x2` and is now `0x5555579560e0`. `rip` was `0x555555562cfc` and is now `0x555555562d01`. The instruction is 5 bytes long (`e8 5d 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 26 to 98 of the 98 steps of `door`.** You find all of them in the extra book [57-walls.pdf](../textbook/steps/57-walls.pdf).

**This page shows the steps 1 to 55 of the 89 steps of `walls`.** You find all of them in the extra book [57-walls.pdf](../textbook/steps/57-walls.pdf).

---

## More Programs

The extra book [57-walls.pdf](../textbook/steps/57-walls.pdf) shows the steps of the other programs of this chapter, too: `broken` (36), `fixed` (36), `flicker` (99), `poster` (123).

[Back to Week 82](WEEK082.md)
