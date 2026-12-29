# Week 29a: Every Line and Every Step in GDB

This is the second notebook of [Week 29](WEEK029.md), *Bits: Shifts and Several Things in One Number*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 28a](../WEEK028/WEEK028a.md) has stopped. There you also find the source code of `color`, and the way into `gdb`.

#### Step 1 of 25, line 50: `push rbx`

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
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555141     <main.main_Pack>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 25, line 52: `mov ebx, RED`

*load red*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Pack>:    mov    ebx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3d               61                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555146     <main.main_Pack+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x3d`. `rip` was `0x555555555141` and is now `0x555555555146`. The instruction is 5 bytes long (`bb 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 25, line 53: `shl ebx, 8`

*make room for green*

```text
(gdb) x/i $rip
=> 0x555555555146 <main.main_Pack+5>:    shl    ebx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3d00             15616                  r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555149     <main.main_Pack+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0011 1101 before = 610000 0000 0000 0000 0011 1101 0000 0000 after = 15616`
- **Registers:**  `rbx` was `0x3d` and is now `0x3d00`. `rip` was `0x555555555146` and is now `0x555555555149`. The instruction is 3 bytes long (`c1 e3 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 25, line 54: `or ebx, GREEN`

*put green in*

```text
(gdb) x/i $rip
=> 0x555555555149 <main.main_Pack+8>:    or     ebx,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3dff             15871                  r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514f     <main.main_Pack+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0011 1101 0000 0000 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0011 1101 1111 1111 result = 15871`
- **Registers:**  `rbx` was `0x3d00` and is now `0x3dff`. `rip` was `0x555555555149` and is now `0x55555555514f`. The instruction is 6 bytes long (`81 cb ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 25, line 55: `shl ebx, 8`

*make room for blue*

```text
(gdb) x/i $rip
=> 0x55555555514f <main.main_Pack+14>:    shl    ebx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3dff00           4062976                r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Pack+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0011 1101 1111 1111 before = 158710000 0000 0011 1101 1111 1111 0000 0000 after = 4062976`
- **Registers:**  `rbx` was `0x3dff` and is now `0x3dff00`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`c1 e3 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 25, line 56: `or ebx, BLUE`

*put blue in*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Pack+17>:    or     ebx,0x8b
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3dff8b           4063115                r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555158     <main.main_Pack+23>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0011 1101 1111 1111 0000 0000 first0000 0000 0000 0000 0000 0000 1000 1011 second0000 0000 0011 1101 1111 1111 1000 1011 result = 4063115`
- **Registers:**  `rbx` was `0x3dff00` and is now `0x3dff8b`. `rip` was `0x555555555152` and is now `0x555555555158`. The instruction is 6 bytes long (`81 cb 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 25, line 57: `lea rdi, [Text_Color]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Pack+23>:    lea    rdi,[rip+0x2eb1]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515f     <main.main_Pack+30>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Color`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555158` and is now `0x55555555515f`. The instruction is 7 bytes long (`48 8d 3d b1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 25, line 58: `mov esi, ebx`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Pack+30>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3dff8b           4063115                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main.main_Pack+32>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 4063115 (in hex `0x3dff8b`). Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x3dff8b`. `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 25, line 59: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Pack+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3dff8b           4063115                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555163     <main.main_Pack+34>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555161` and is now `0x555555555163`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 25, line 60: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Pack+34>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555168
(gdb) continue
(gdb) info registers
* rax 0xd                13                   * r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115              * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555168     <main.main_Unpack>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x3dff8b` and is now `0x4`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555163` and is now `0x555555555168`. The instruction is 5 bytes long (`e8 c8 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 25, line 62: `lea rdi, [Text_Green]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Unpack>:    lea    rdi,[rip+0x2ead]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516f     <main.main_Unpack+7>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rdi`. This is the address of `Text_Green`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x55555555801c`. `rip` was `0x555555555168` and is now `0x55555555516f`. The instruction is 7 bytes long (`48 8d 3d ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 25, line 63: `mov esi, ebx`

*copy the color*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Unpack+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3dff8b           4063115                r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Unpack+9>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 4063115 (in hex `0x3dff8b`). Before, `esi` held `4`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x4` and is now `0x3dff8b`. `rip` was `0x55555555516f` and is now `0x555555555171`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 25, line 64: `shr esi, 8`

*move green to the right*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Unpack+9>:    shr    esi,0x8
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3dff             15871                  r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Unpack+1…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It moves all bits of `esi` 8 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0011 1101 1111 1111 1000 1011 before = 40631150000 0000 0000 0000 0011 1101 1111 1111 after = 15871`
- **Registers:**  `rsi` was `0x3dff8b` and is now `0x3dff`. `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`c1 ee 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 25, line 65: `and esi, 0xFF`

*keep only green*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Unpack+12>:    and    esi,0xff
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517a     <main.main_Unpack+1…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0011 1101 1111 1111 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0000 0000 1111 1111 result = 255`
- **Registers:**  `rsi` was `0x3dff` and is now `0xff`. `rip` was `0x555555555174` and is now `0x55555555517a`. The instruction is 6 bytes long (`81 e6 ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 25, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Unpack+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517c     <main.main_Unpack+2…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x55555555517a` and is now `0x55555555517c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 25, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Unpack+20>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555181
(gdb) continue
(gdb) info registers
* rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115              * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555181     <main.main_Dark>    gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x9`. `rsi` was `0xff` and is now `0x7fffffffe811`. `rdi` was `0x55555555801c` and is now `0x7fffffffe7e0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`e8 af fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 25, line 69: `lea rdi, [Text_Dark]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Dark>:    lea    rdi,[rip+0x2ea0]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555188     <main.main_Dark+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdi`. This is the address of `Text_Dark`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558028`. `rip` was `0x555555555181` and is now `0x555555555188`. The instruction is 7 bytes long (`48 8d 3d a0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 25, line 70: `mov esi, ebx`

*copy the color*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Dark+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3dff8b           4063115                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518a     <main.main_Dark+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 4063115 (in hex `0x3dff8b`). Before, `esi` held `0xffffe811` (with a sign that is -6127). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x3dff8b`. `rip` was `0x555555555188` and is now `0x55555555518a`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 25, line 71: `shr esi, 1`

*halve everything*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Dark+9>:    shr    esi,1
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1effc5           2031557                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518c     <main.main_Dark+11>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It moves all bits of `esi` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0011 1101 1111 1111 1000 1011 before = 40631150000 0000 0001 1110 1111 1111 1100 0101 after = 2031557`
- **Registers:**  `rsi` was `0x3dff8b` and is now `0x1effc5`. `rip` was `0x55555555518a` and is now `0x55555555518c`. The instruction is 2 bytes long (`d1 ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 25, line 72: `and esi, 0x7F7F7F`

*remove bits from the neighbor*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Dark+11>:    and    esi,0x7f7f7f
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1e7f45           1998661                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555192     <main.main_Dark+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0001 1110 1111 1111 1100 0101 first0000 0000 0111 1111 0111 1111 0111 1111 second0000 0000 0001 1110 0111 1111 0100 0101 result = 1998661`
- **Registers:**  `rsi` was `0x1effc5` and is now `0x1e7f45`. `rip` was `0x55555555518c` and is now `0x555555555192`. The instruction is 6 bytes long (`81 e6 7f 7f 7f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 25, line 73: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Dark+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e7f45           1998661                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555194     <main.main_Dark+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `9`.
- **Registers:**  `rax` was `0x9` and is now `0x0`. `rip` was `0x555555555192` and is now `0x555555555194`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 25, line 74: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Dark+19>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555199
(gdb) continue
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555199     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x1e7f45` and is now `0x7fffffffe811`. `rdi` was `0x555555558028` and is now `0x7fffffffe7e0`. `rip` was `0x555555555194` and is now `0x555555555199`. The instruction is 5 bytes long (`e8 97 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 25, line 76: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3dff8b           4063115                r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x555555555199` and is now `0x55555555519b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 25, line 77: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519b <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555519c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x3dff8b` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555519b` and is now `0x55555555519c`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 25, line 78: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x6458efb9b1ce0147
(gdb) x/36xb 0x555555558010
0x555555558010:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x555555558018:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x555555558020:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x555555558028:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x555555558030:    0x36    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555519c` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [21-bits.pdf](../textbook/steps/21-bits.pdf) shows the steps of the other programs of this chapter, too: `broken` (3), `fixed` (3), `gaps` (4), `order` (4), `pack` (16), `passable` (6), `switches` (6), `trace` (8).

[Back to Week 29](WEEK029.md)
