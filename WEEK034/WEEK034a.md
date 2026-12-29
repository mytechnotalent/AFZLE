# Week 34a: Every Line and Every Step in GDB

This is the second notebook of [Week 34](WEEK034.md), *The Stack: Your Own Room and Stack Overflow*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 33a](../WEEK033/WEEK033a.md) has stopped. There you also find the source code of `digits`, and the way into `gdb`.

#### Step 1 of 80, line 37: `push rbx`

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
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 80, line 38: `push r12`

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
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 80, line 39: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555145     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555143` and is now `0x555555555145`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 80, line 40: `mov ebx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555145 <main+5>:    mov    ebx,0x1fb
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x1fb              507                    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514a     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It puts the number 507 (in hex `0x1fb`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1fb`. `rip` was `0x555555555145` and is now `0x55555555514a`. The instruction is 5 bytes long (`bb fb 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 80, line 41: `mov r12d, BASE`

*load the divisor*

```text
(gdb) x/i $rip
=> 0x55555555514a <main+10>:    mov    r12d,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1fb              507                    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555150     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It puts the number 10 (in hex `0xa`) into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0xa`. `rip` was `0x55555555514a` and is now `0x555555555150`. The instruction is 6 bytes long (`41 bc 0a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 80, line 42: `mov r13d, 0`

*no digit is on the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <main+16>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1fb              507                    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944      * r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555156     <main.main_Split>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `1`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x555555555150` and is now `0x555555555156`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 80, line 44: `mov eax, ebx`

*load what is left*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Split>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1fb              507                    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555158     <main.main_Split+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is 507 (in hex `0x1fb`). Before, `eax` held `0xf7e19de8`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x1fb`. `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 80, line 45: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Split+2>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1fb              507                    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Split+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0xffffeb08` (with a sign that is -5368).
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x0`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 80, line 46: `div r12d`

*edx is the last digit*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Split+4>:    div    r12d
(gdb) stepi
(gdb) info registers
* rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1fb              507                    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x7                7                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515d     <main.main_Split+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 507. It is divided by `r12d`, which is 10. Division gives two results: 507 : 10 = 50, remainder 7. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x1fb` and is now `0x32`. `rdx` was `0x0` and is now `0x7`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`41 f7 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 80, line 47: `mov ebx, eax`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Split+7>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Split+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 50 (in hex `0x32`). Before, `ebx` held 507 (in hex `0x1fb`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x1fb` and is now `0x32`. `rip` was `0x55555555515d` and is now `0x55555555515f`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 80, line 48: `push rdx`

*put the digit on the stack*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Split+9>:    push   rdx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555160     <main.main_Split+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `7` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555515f` and is now `0x555555555160`. The instruction is 1 byte long (`52`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `07 00 00 00 00 00 00 00`. As a number that is `7`.

#### Step 12 of 80, line 49: `inc r13d`

*count it*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Split+10>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944      * r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <main.main_Split+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 80, line 50: `cmp ebx, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Split+13>:    cmp    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555166     <main.main_Split+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `cmp` compares `ebx`, which holds 50 (in hex `0x32`), with the number `0`. Secretly it subtracts: 50 − 0 = 50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555166`. The instruction is 3 bytes long (`83 fb 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 80, line 51: `jne .main_Split`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Split+16>:    jne    0x555555555156 <main.main_Split>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <main.main_Split>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Split`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555166` and is now `0x555555555156`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 80, line 44: `mov eax, ebx`

*load what is left*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Split>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <main.main_Split+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is 50 (in hex `0x32`). The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 80, line 45: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Split+2>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <main.main_Split+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `7`.
- **Registers:**  `rdx` was `0x7` and is now `0x0`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 80, line 46: `div r12d`

*edx is the last digit*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Split+4>:    div    r12d
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515d     <main.main_Split+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 50. It is divided by `r12d`, which is 10. Division gives two results: 50 : 10 = 5, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x32` and is now `0x5`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`41 f7 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 80, line 47: `mov ebx, eax`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Split+7>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515f     <main.main_Split+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `5`. Before, `ebx` held 50 (in hex `0x32`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x32` and is now `0x5`. `rip` was `0x55555555515d` and is now `0x55555555515f`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 80, line 48: `push rdx`

*put the digit on the stack*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Split+9>:    push   rdx
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555160     <main.main_Split+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x55555555515f` and is now `0x555555555160`. The instruction is 1 byte long (`52`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 20 of 80, line 49: `inc r13d`

*count it*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Split+10>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944      * r13 0x2                2                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555163     <main.main_Split+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 80, line 50: `cmp ebx, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Split+13>:    cmp    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x2                2                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555166     <main.main_Split+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `ebx`, which holds `5`, with the number `0`. Secretly it subtracts: 5 − 0 = 5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555166`. The instruction is 3 bytes long (`83 fb 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 80, line 51: `jne .main_Split`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Split+16>:    jne    0x555555555156 <main.main_Split>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x2                2                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555156     <main.main_Split>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Split`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555166` and is now `0x555555555156`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 80, line 44: `mov eax, ebx`

*load what is left*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Split>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x2                2                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555158     <main.main_Split+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `5`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 80, line 45: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Split+2>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x2                2                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515a     <main.main_Split+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 80, line 46: `div r12d`

*edx is the last digit*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Split+4>:    div    r12d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x2                2                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515d     <main.main_Split+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 5. It is divided by `r12d`, which is 10. Division gives two results: 5 : 10 = 0, remainder 5. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rdx` was `0x0` and is now `0x5`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`41 f7 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 80, line 47: `mov ebx, eax`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Split+7>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x2                2                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515f     <main.main_Split+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `0`. Before, `ebx` held `5`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x5` and is now `0x0`. `rip` was `0x55555555515d` and is now `0x55555555515f`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 80, line 48: `push rdx`

*put the digit on the stack*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Split+9>:    push   rdx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x2                2                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555160     <main.main_Split+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000000000000005    0x0000000000000000
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a0` becomes `0x7fffffffe998`. Then the number `5` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x55555555515f` and is now `0x555555555160`. The instruction is 1 byte long (`52`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `05 00 00 00 00 00 00 00`. As a number that is `5`.

#### Step 28 of 80, line 49: `inc r13d`

*count it*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Split+10>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944      * r13 0x3                3                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555163     <main.main_Split+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000000000000005    0x0000000000000000
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 80, line 50: `cmp ebx, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Split+13>:    cmp    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555166     <main.main_Split+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000000000000005    0x0000000000000000
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** `cmp` compares `ebx`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555166`. The instruction is 3 bytes long (`83 fb 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 80, line 51: `jne .main_Split`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Split+16>:    jne    0x555555555156 <main.main_Split>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555168     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000000000000005    0x0000000000000000
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555166` and is now `0x555555555168`. The instruction is 2 bytes long (`75 ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 80, line 53: `pop rdi`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Show>:    pop    rdi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
* rdi 0x5                5                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555169     <main.main_Show+1>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rdi`: `5`. Then `rsp` becomes 8 larger: `0x7fffffffe998` becomes `0x7fffffffe9a0`.
- **Registers:**  `rdi` was `0x1` and is now `0x5`. `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555168` and is now `0x555555555169`. The instruction is 1 byte long (`5f`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `05 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 80, line 54: `add edi, '0'`

*turn it into a letter*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Show+1>:    add    edi,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
* rdi 0x35               53                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516c     <main.main_Show+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `edi` held `5`. The processor calculates 5 + 48 = 53 and puts the result into `edi`.
- **Registers:**  `rdi` was `0x5` and is now `0x35`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`83 c7 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 80, line 55: `call Put`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Show+4>:    call   0x555555555188 <Put.Put_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
  rdi 0x35               53                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555188     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555171    0x0000000000000000
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x55555555516c` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 34 of 80, line 78: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555188 <Put.Put_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
  rdi 0x35               53                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555189     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `0x7fffffffea70` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555188` and is now `0x555555555189`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `70 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea70`.

#### Step 35 of 80, line 79: `mov rbp, rsp`

*remember where rsp is*

```text
(gdb) x/i $rip
=> 0x555555555189 <Put.Put_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
  rdi 0x35               53                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe990     0x7fffffffe990         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518c     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe990`. Before, `rbp` held `0x7fffffffea70`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffea70` and is now `0x7fffffffe990`. `rip` was `0x555555555189` and is now `0x55555555518c`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 80, line 80: `and rsp, -16`

*round down to 16 bytes*

```text
(gdb) x/i $rip
=> 0x55555555518c <Put.Put_Push_Registers+4>:    and    rsp,0xfffffffffffffff0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
  rdi 0x35               53                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe990     0x7fffffffe990         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555190     <Put.Put_Show>      gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0111 1111 1111 1111 1111 1111 1111 1111 1110 1001 1001 0000 first1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0111 1111 1111 1111 1111 1111 1111 1111 1110 1001 1001 0000 result = 0x7fffffffe990`
- **Registers:**  `rip` was `0x55555555518c` and is now `0x555555555190`. The instruction is 4 bytes long (`48 83 e4 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 80, line 82: `call putchar wrt ..plt`

*show the letter*

```text
(gdb) x/i $rip
=> 0x555555555190 <Put.Put_Show>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555195
(gdb) continue
(gdb) info registers
* rax 0x35               53                   * r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240      * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
* rsi 0x555555559010     93824992251920         r13 0x3                3                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe990     0x7fffffffe990         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555195     <Put.Put_Pop_Regist…   gs_base 0x0                0
* r8  0x7ffff7e13580     140737352119680      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 53 (in hex `0x35`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x35`. `rcx` was `0x555555557dc0` and is now `0x7ffff7e14750`. `rdx` was `0x5` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffeaf8` and is now `0x555555559010`. `rdi` was `0x35` and is now `0x7ffff7e13580`. `r8` was `0x7ffff7e12680` and is now `0x7ffff7e13580`. `r9` was `0x7ffff7e13fa0` and is now `0x7ffff7e12ac8`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555190` and is now `0x555555555195`. The instruction is 5 bytes long (`e8 9b fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 80, line 84: `mov rsp, rbp`

*go back to the old place*

```text
(gdb) x/i $rip
=> 0x555555555195 <Put.Put_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x3                3                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe990     0x7fffffffe990         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555198     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is `0x7fffffffe990`. The same number was already there, so nothing looks different, but the copy did happen. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555195` and is now `0x555555555198`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 80, line 85: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <Put.Put_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x3                3                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555199     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555171    0x0000000000000000
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffea70`. Then `rsp` becomes 8 larger: `0x7fffffffe990` becomes `0x7fffffffe998`.
- **Registers:**  `rbp` was `0x7fffffffe990` and is now `0x7fffffffea70`. `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe990`. There stood `70 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 40 of 80, line 86: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555199 <Put.Put_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x3                3                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555171     <main.main_Show+9>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555199` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 80, line 56: `dec r13d`

*one digit less*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Show+9>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920       * r13 0x2                2                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <main.main_Show+12>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `r13d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r13` was `0x3` and is now `0x2`. `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 80, line 57: `jnz .main_Show`

*repeat for all digits*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Show+12>:    jne    0x555555555168 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x2                2                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555168     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555168`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 80, line 53: `pop rdi`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Show>:    pop    rdi
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x2                2                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555169     <main.main_Show+1>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rdi`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x0`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555168` and is now `0x555555555169`. The instruction is 1 byte long (`5f`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 80, line 54: `add edi, '0'`

*turn it into a letter*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Show+1>:    add    edi,0x30
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x2                2                      fs     0x0                0
* rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555516c     <main.main_Show+4>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `edi` held `0`. The processor calculates 0 + 48 = 48 and puts the result into `edi`.
- **Registers:**  `rdi` was `0x0` and is now `0x30`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`83 c7 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 80, line 55: `call Put`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Show+4>:    call   0x555555555188 <Put.Put_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x2                2                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555188     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000555555555171    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x55555555516c` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 46 of 80, line 78: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555188 <Put.Put_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x2                2                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555189     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a0` becomes `0x7fffffffe998`. Then the number `0x7fffffffea70` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555188` and is now `0x555555555189`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `70 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea70`.

#### Step 47 of 80, line 79: `mov rbp, rsp`

*remember where rsp is*

```text
(gdb) x/i $rip
=> 0x555555555189 <Put.Put_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x2                2                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe998     0x7fffffffe998         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555518c     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe998`. Before, `rbp` held `0x7fffffffea70`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffea70` and is now `0x7fffffffe998`. `rip` was `0x555555555189` and is now `0x55555555518c`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 80, line 80: `and rsp, -16`

*round down to 16 bytes*

```text
(gdb) x/i $rip
=> 0x55555555518c <Put.Put_Push_Registers+4>:    and    rsp,0xfffffffffffffff0
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559010     93824992251920         r13 0x2                2                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe998     0x7fffffffe998         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555190     <Put.Put_Show>      gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007fffffffea70
0x7fffffffe9a0:    0x0000555555555171    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0111 1111 1111 1111 1111 1111 1111 1111 1110 1001 1001 1000 first1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0111 1111 1111 1111 1111 1111 1111 1111 1110 1001 1001 0000 result = 0x7fffffffe990`
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x55555555518c` and is now `0x555555555190`. The instruction is 4 bytes long (`48 83 e4 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 49 of 80, line 82: `call putchar wrt ..plt`

*show the letter*

```text
(gdb) x/i $rip
=> 0x555555555190 <Put.Put_Show>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555195
(gdb) continue
(gdb) info registers
* rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
* rsi 0x555555559012     93824992251922         r13 0x2                2                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe998     0x7fffffffe998         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555195     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x00007fffffffea70
0x7fffffffe9a0:    0x0000555555555171    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 48 (in hex `0x30`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x35` and is now `0x30`. `rsi` was `0x555555559010` and is now `0x555555559012`. `rdi` was `0x30` and is now `0x7ffff7e13580`. `rip` was `0x555555555190` and is now `0x555555555195`. The instruction is 5 bytes long (`e8 9b fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 80, line 84: `mov rsp, rbp`

*go back to the old place*

```text
(gdb) x/i $rip
=> 0x555555555195 <Put.Put_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x2                2                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe998     0x7fffffffe998         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555198     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is `0x7fffffffe998`. Before, `rsp` held `0x7fffffffe990`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x555555555195` and is now `0x555555555198`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 80, line 85: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <Put.Put_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x2                2                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555199     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000555555555171    0x0000000000000007
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffea70`. Then `rsp` becomes 8 larger: `0x7fffffffe998` becomes `0x7fffffffe9a0`.
- **Registers:**  `rbp` was `0x7fffffffe998` and is now `0x7fffffffea70`. `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `70 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 80, line 86: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555199 <Put.Put_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x2                2                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555171     <main.main_Show+9>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555199` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 80, line 56: `dec r13d`

*one digit less*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Show+9>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922       * r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555174     <main.main_Show+12>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `r13d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r13` was `0x2` and is now `0x1`. `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 80, line 57: `jnz .main_Show`

*repeat for all digits*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Show+12>:    jne    0x555555555168 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555168     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000007    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555168`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 80, line 53: `pop rdi`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Show>:    pop    rdi
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x1                1                      fs     0x0                0
* rdi 0x7                7                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Show+1>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rdi`: `7`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x7`. `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555168` and is now `0x555555555169`. The instruction is 1 byte long (`5f`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `07 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 80, line 54: `add edi, '0'`

*turn it into a letter*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Show+1>:    add    edi,0x30
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x1                1                      fs     0x0                0
* rdi 0x37               55                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Show+4>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `edi` held `7`. The processor calculates 7 + 48 = 55 and puts the result into `edi`.
- **Registers:**  `rdi` was `0x7` and is now `0x37`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`83 c7 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 80, line 55: `call Put`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Show+4>:    call   0x555555555188 <Put.Put_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x1                1                      fs     0x0                0
  rdi 0x37               55                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555188     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555171    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555516c` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 58 of 80, line 78: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555188 <Put.Put_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x1                1                      fs     0x0                0
  rdi 0x37               55                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555189     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0x7fffffffea70` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555188` and is now `0x555555555189`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `70 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea70`.

#### Step 59 of 80, line 79: `mov rbp, rsp`

*remember where rsp is*

```text
(gdb) x/i $rip
=> 0x555555555189 <Put.Put_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x1                1                      fs     0x0                0
  rdi 0x37               55                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518c     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe9a0`. Before, `rbp` held `0x7fffffffea70`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffea70` and is now `0x7fffffffe9a0`. `rip` was `0x555555555189` and is now `0x55555555518c`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 80, line 80: `and rsp, -16`

*round down to 16 bytes*

```text
(gdb) x/i $rip
=> 0x55555555518c <Put.Put_Push_Registers+4>:    and    rsp,0xfffffffffffffff0
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559012     93824992251922         r13 0x1                1                      fs     0x0                0
  rdi 0x37               55                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555190     <Put.Put_Show>      gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0111 1111 1111 1111 1111 1111 1111 1111 1110 1001 1010 0000 first1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0111 1111 1111 1111 1111 1111 1111 1111 1110 1001 1010 0000 result = 0x7fffffffe9a0`
- **Registers:**  `rip` was `0x55555555518c` and is now `0x555555555190`. The instruction is 4 bytes long (`48 83 e4 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 80, line 82: `call putchar wrt ..plt`

*show the letter*

```text
(gdb) x/i $rip
=> 0x555555555190 <Put.Put_Show>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555195
(gdb) continue
(gdb) info registers
* rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
* rsi 0x555555559013     93824992251923         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555195     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 55 (in hex `0x37`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x30` and is now `0x37`. `rsi` was `0x555555559012` and is now `0x555555559013`. `rdi` was `0x37` and is now `0x7ffff7e13580`. `rip` was `0x555555555190` and is now `0x555555555195`. The instruction is 5 bytes long (`e8 9b fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 80, line 84: `mov rsp, rbp`

*go back to the old place*

```text
(gdb) x/i $rip
=> 0x555555555195 <Put.Put_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555198     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555171
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is `0x7fffffffe9a0`. The same number was already there, so nothing looks different, but the copy did happen. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555195` and is now `0x555555555198`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 80, line 85: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <Put.Put_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555199     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555171    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffea70`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbp` was `0x7fffffffe9a0` and is now `0x7fffffffea70`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `70 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 80, line 86: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555199 <Put.Put_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <main.main_Show+9>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555199` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 80, line 56: `dec r13d`

*one digit less*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Show+9>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923       * r13 0x0                0                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555174     <main.main_Show+12>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `r13d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 80, line 57: `jnz .main_Show`

*repeat for all digits*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Show+12>:    jne    0x555555555168 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x0                0                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main.main_End>     gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555176`. The instruction is 2 bytes long (`75 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 80, line 59: `mov edi, 10`

*load the code for a new line*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_End>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x0                0                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <main.main_End+5>   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0xa`. `rip` was `0x555555555176` and is now `0x55555555517b`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 80, line 60: `call Put`

*end the line*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_End+5>:    call   0x555555555188 <Put.Put_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x0                0                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555188     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555180    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555180`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555517b` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `80 51 55 55 55 55 00 00`. As a number that is `0x555555555180`.

#### Step 69 of 80, line 78: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555188 <Put.Put_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x0                0                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555189     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555180
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0x7fffffffea70` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555188` and is now `0x555555555189`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `70 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea70`.

#### Step 70 of 80, line 79: `mov rbp, rsp`

*remember where rsp is*

```text
(gdb) x/i $rip
=> 0x555555555189 <Put.Put_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x0                0                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518c     <Put.Put_Push_Regis…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555180
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe9a0`. Before, `rbp` held `0x7fffffffea70`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffea70` and is now `0x7fffffffe9a0`. `rip` was `0x555555555189` and is now `0x55555555518c`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 80, line 80: `and rsp, -16`

*round down to 16 bytes*

```text
(gdb) x/i $rip
=> 0x55555555518c <Put.Put_Push_Registers+4>:    and    rsp,0xfffffffffffffff0
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559013     93824992251923         r13 0x0                0                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555190     <Put.Put_Show>      gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555180
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0111 1111 1111 1111 1111 1111 1111 1111 1110 1001 1010 0000 first1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0111 1111 1111 1111 1111 1111 1111 1111 1110 1001 1010 0000 result = 0x7fffffffe9a0`
- **Registers:**  `rip` was `0x55555555518c` and is now `0x555555555190`. The instruction is 4 bytes long (`48 83 e4 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 80, line 82: `call putchar wrt ..plt`

*show the letter*

```text
(gdb) x/i $rip
=> 0x555555555190 <Put.Put_Show>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 5 at 0x555555555195
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
* rsi 0x555555559014     93824992251924         r13 0x0                0                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555195     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555180
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x37` and is now `0xa`. `rsi` was `0x555555559013` and is now `0x555555559014`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x555555555190` and is now `0x555555555195`. The instruction is 5 bytes long (`e8 9b fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 80, line 84: `mov rsp, rbp`

*go back to the old place*

```text
(gdb) x/i $rip
=> 0x555555555195 <Put.Put_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559014     93824992251924         r13 0x0                0                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555198     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x0000555555555180
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is `0x7fffffffe9a0`. The same number was already there, so nothing looks different, but the copy did happen. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555195` and is now `0x555555555198`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 80, line 85: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <Put.Put_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559014     93824992251924         r13 0x0                0                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555199     <Put.Put_Pop_Regist…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555180    0x0000000000000001
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffea70`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbp` was `0x7fffffffe9a0` and is now `0x7fffffffea70`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `70 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 75 of 80, line 86: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555199 <Put.Put_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559014     93824992251924         r13 0x0                0                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555180`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555199` and is now `0x555555555180`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `80 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 76 of 80, line 62: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559014     93824992251924         r13 0x0                0                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555182     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x555555555180` and is now `0x555555555182`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 80, line 63: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555182 <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0xa                10                     es     0x0                0
  rsi 0x555555559014     93824992251924       * r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555184     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `r13` was `0x0` and is now `0x1`. `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 78 of 80, line 64: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555559014     93824992251924         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0xa` and is now `0x7fffffffeaf8`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 79 of 80, line 65: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555559014     93824992251924         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555187     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555186` and is now `0x555555555187`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 80 of 80, line 66: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555559014     93824992251924         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e13580     140737352119680        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xd4fb8c1ad1726b3c
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555187` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [24-stack.pdf](../textbook/steps/24-stack.pdf) shows the steps of the other programs of this chapter, too: `broken` (5), `calculator` (16), `fixed` (6), `order` (7), `trace` (8), `undo` (11).

[Back to Week 34](WEEK034.md)
