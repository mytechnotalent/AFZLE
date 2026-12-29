# Week 6a: Every Line and Every Step in GDB

This is the second notebook of [Week 6](WEEK006.md), *Gates: Building Everything from NAND and Choosing with a Multiplexer*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 5a](../WEEK005/WEEK005a.md) has stopped. There you also find the source code of `gates`, and the way into `gdb`.

#### Step 71 of 381, line 121: `call Nand`

*second gate*

```text
(gdb) x/i $rip
=> 0x5555555551d3 <main.main_Xor+5>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551d8    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551d3` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `d8 51 55 55 55 55 00 00`. As a number that is `0x5555555551d8`.

#### Step 72 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551d8    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551d8    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d8     <main.main_Xor+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551d8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `d8 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 75 of 381, line 122: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Xor+10>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551da     <main.main_Xor+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x5555555551d8` and is now `0x5555555551da`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 381, line 123: `mov eax, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x5555555551da <main.main_Xor+12>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551dd     <main.main_Xor+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x5555555551da` and is now `0x5555555551dd`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 381, line 124: `mov ecx, r13d`

*load the result of NAND*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main.main_Xor+15>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e0     <main.main_Xor+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551dd` and is now `0x5555555551e0`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 381, line 125: `call Nand`

*third gate*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <main.main_Xor+18>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551e5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551e5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551e0` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `e5 51 55 55 55 55 00 00`. As a number that is `0x5555555551e5`.

#### Step 79 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551e5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551e5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e5     <main.main_Xor+23>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551e5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551e5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `e5 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 82 of 381, line 126: `mov ecx, edx`

*load the second result*

```text
(gdb) x/i $rip
=> 0x5555555551e5 <main.main_Xor+23>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e7     <main.main_Xor+25>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551e5` and is now `0x5555555551e7`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 381, line 127: `call Nand`

*the fourth gate makes XOR*

```text
(gdb) x/i $rip
=> 0x5555555551e7 <main.main_Xor+25>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ec    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ec`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551e7` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `ec 51 55 55 55 55 00 00`. As a number that is `0x5555555551ec`.

#### Step 84 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ec    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ec    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ec     <main.main_Xor+30>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ec`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551ec`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `ec 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 87 of 381, line 128: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ec <main.main_Xor+30>:    call   0x555555555146 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551f1    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551f1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551ec` and is now `0x555555555146`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `f1 51 55 55 55 55 00 00`. As a number that is `0x5555555551f1`.

#### Step 88 of 381, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555146 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514a     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551f1
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 89 of 381, line 64: `mov esi, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x55555555514a <Show.Show_Push_Registers+4>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514c     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551f1
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `0`. Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x0`. `rip` was `0x55555555514a` and is now `0x55555555514c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 381, line 65: `lea rdi, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Push_Registers+6>:    lea    rdi,[rip+0x2ee0]        # 0x555555558033
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555153     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551f1
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558033` goes into `rdi`. This is the address of `Text_Bit`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558033`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 3d e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 381, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show.Show_Push_Registers+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551f1
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 381, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show.Show_Push_Registers+15>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 6 at 0x55555555515a
(gdb) continue
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551f1
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x1` and is now `0x0`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558033` and is now `0x7fffffffe7b0`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`e8 d6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 381, line 69: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515e     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551f1    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 8 = 0x7fffffffe998 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x55555555515a` and is now `0x55555555515e`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 94 of 381, line 70: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515e <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551f1     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551f1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x55555555515e` and is now `0x5555555551f1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `f1 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 95 of 381, line 130: `lea rdi, [Text_End]`

*load address of the new line*

```text
(gdb) x/i $rip
=> 0x5555555551f1 <main.main_Next>:    lea    rdi,[rip+0x2e42]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551f8     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_End`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x55555555803a`. `rip` was `0x5555555551f1` and is now `0x5555555551f8`. The instruction is 7 bytes long (`48 8d 3d 42 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 381, line 131: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551f8 <main.main_Next+7>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551fa     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `5`.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rip` was `0x5555555551f8` and is now `0x5555555551fa`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 381, line 132: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551fa <main.main_Next+9>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                    * r10 0x55555555803a     93824992247866         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ff     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rsi` was `0x7fffffffe7e1` and is now `0x7fffffffe7f1`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7c0`. `r9` was `0x0` and is now `0x4`. `r10` was `0x1` and is now `0x55555555803a`. `rip` was `0x5555555551fa` and is now `0x5555555551ff`. The instruction is 5 bytes long (`e8 31 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 98 of 381, line 133: `xor r12d, 1`

*change b*

```text
(gdb) x/i $rip
=> 0x5555555551ff <main.main_Next+14>:    xor    r12d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555555803a     93824992247866         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555203     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x5555555551ff` and is now `0x555555555203`. The instruction is 4 bytes long (`41 83 f4 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 381, line 134: `jnz .main_Inputs`

*repeat if b is 1 now*

```text
(gdb) x/i $rip
=> 0x555555555203 <main.main_Next+18>:    jne    0x555555555177 <main.main_Inputs>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555555803a     93824992247866         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555177     <main.main_Inputs>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Inputs`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555203` and is now `0x555555555177`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 381, line 91: `lea rdi, [Text_Inputs]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Inputs>:    lea    rdi,[rip+0x2eac]        # 0x55555555802a
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555555803a     93824992247866         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517e     <main.main_Inputs+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802a` goes into `rdi`. This is the address of `Text_Inputs`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x55555555802a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d ac 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 381, line 92: `mov esi, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Inputs+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555555803a     93824992247866         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <main.main_Inputs+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `0`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x0`. `rip` was `0x55555555517e` and is now `0x555555555180`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 381, line 93: `mov edx, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Inputs+9>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555555803a     93824992247866         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555183     <main.main_Inputs+1…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `1`. Before, `edx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x555555555180` and is now `0x555555555183`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 381, line 94: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Inputs+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555555803a     93824992247866         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555185     <main.main_Inputs+1…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555183` and is now `0x555555555185`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 381, line 95: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Inputs+14>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 7 at 0x55555555518a
(gdb) continue
(gdb) info registers
* rax 0x6                6                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518a     <main.main_Nand>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x6`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7f1`. `rdi` was `0x55555555802a` and is now `0x7fffffffe7c0`. `r9` was `0x4` and is now `0x0`. `r10` was `0x55555555803a` and is now `0x1`. `rip` was `0x555555555185` and is now `0x55555555518a`. The instruction is 5 bytes long (`e8 a6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 105 of 381, line 97: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Nand>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518c     <main.main_Nand+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `6`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x55555555518a` and is now `0x55555555518c`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 381, line 98: `mov ecx, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Nand+2>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518f     <main.main_Nand+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x55555555518c` and is now `0x55555555518f`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 381, line 99: `call Nand`

*one gate*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Nand+5>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555194    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555194`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x55555555518f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `94 51 55 55 55 55 00 00`. As a number that is `0x555555555194`.

#### Step 108 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555194    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555194    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555194     <main.main_Nand+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555194`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x555555555194`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `94 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 111 of 381, line 100: `mov r13d, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Nand+10>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555197     <main.main_Nand+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555194` and is now `0x555555555197`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 381, line 101: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Nand+13>:    call   0x555555555146 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x000055555555519c    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555519c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555197` and is now `0x555555555146`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `9c 51 55 55 55 55 00 00`. As a number that is `0x55555555519c`.

#### Step 113 of 381, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555146 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514a     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 114 of 381, line 64: `mov esi, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x55555555514a <Show.Show_Push_Registers+4>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514c     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `1`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x1`. `rip` was `0x55555555514a` and is now `0x55555555514c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 381, line 65: `lea rdi, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Push_Registers+6>:    lea    rdi,[rip+0x2ee0]        # 0x555555558033
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555153     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558033` goes into `rdi`. This is the address of `Text_Bit`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558033`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 3d e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 381, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show.Show_Push_Registers+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 381, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show.Show_Push_Registers+15>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 8 at 0x55555555515a
(gdb) continue
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558033` and is now `0x7fffffffe7b0`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`e8 d6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 118 of 381, line 69: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515e     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x000055555555519c    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 8 = 0x7fffffffe998 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x55555555515a` and is now `0x55555555515e`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 119 of 381, line 70: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515e <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519c     <main.main_And>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555519c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x55555555515e` and is now `0x55555555519c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `9c 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 120 of 381, line 103: `mov eax, r13d`

*load the result of NAND*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_And>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519f     <main.main_And+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `1`. Before, `eax` held `5`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `rip` was `0x55555555519c` and is now `0x55555555519f`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 381, line 104: `mov ecx, r13d`

*load it again*

```text
(gdb) x/i $rip
=> 0x55555555519f <main.main_And+3>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a2     <main.main_And+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x55555555519f` and is now `0x5555555551a2`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 381, line 105: `call Nand`

*a second gate turns it around*

```text
(gdb) x/i $rip
=> 0x5555555551a2 <main.main_And+6>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551a7    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551a2` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `a7 51 55 55 55 55 00 00`. As a number that is `0x5555555551a7`.

#### Step 123 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551a7    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551a7    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a7     <main.main_And+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551a7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551a7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `a7 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 126 of 381, line 106: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <main.main_And+11>:    call   0x555555555146 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ac    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ac`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551a7` and is now `0x555555555146`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `ac 51 55 55 55 55 00 00`. As a number that is `0x5555555551ac`.

#### Step 127 of 381, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555146 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514a     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 128 of 381, line 64: `mov esi, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x55555555514a <Show.Show_Push_Registers+4>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514c     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `0`. Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x0`. `rip` was `0x55555555514a` and is now `0x55555555514c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 381, line 65: `lea rdi, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Push_Registers+6>:    lea    rdi,[rip+0x2ee0]        # 0x555555558033
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555153     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558033` goes into `rdi`. This is the address of `Text_Bit`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558033`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 3d e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 381, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show.Show_Push_Registers+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 381, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show.Show_Push_Registers+15>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 9 at 0x55555555515a
(gdb) continue
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558033` and is now `0x7fffffffe7b0`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`e8 d6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 132 of 381, line 69: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515e     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ac    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 8 = 0x7fffffffe998 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x55555555515a` and is now `0x55555555515e`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 133 of 381, line 70: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515e <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ac     <main.main_Or>      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ac`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x55555555515e` and is now `0x5555555551ac`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `ac 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 134 of 381, line 108: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x5555555551ac <main.main_Or>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ae     <main.main_Or+2>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `5`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 381, line 109: `mov ecx, ebx`

*load a again*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main.main_Or+2>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b0     <main.main_Or+4>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551ae` and is now `0x5555555551b0`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 381, line 110: `call Nand`

*turn a around*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main.main_Or+4>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551b5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551b5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551b0` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `b5 51 55 55 55 55 00 00`. As a number that is `0x5555555551b5`.

#### Step 137 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551b5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551b5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b5     <main.main_Or+9>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551b5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551b5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `b5 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 140 of 381, line 111: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <main.main_Or+9>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b7     <main.main_Or+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x5555555551b5` and is now `0x5555555551b7`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 381, line 112: `mov eax, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main.main_Or+11>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ba     <main.main_Or+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551b7` and is now `0x5555555551ba`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 381, line 113: `mov ecx, r12d`

*load b again*

```text
(gdb) x/i $rip
=> 0x5555555551ba <main.main_Or+14>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551bd     <main.main_Or+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x5555555551ba` and is now `0x5555555551bd`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 381, line 114: `call Nand`

*turn b around*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main.main_Or+17>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c2    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551bd` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `c2 51 55 55 55 55 00 00`. As a number that is `0x5555555551c2`.

#### Step 144 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c2    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c2    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c2     <main.main_Or+22>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551c2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `c2 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 147 of 381, line 115: `mov ecx, edx`

*load the turned a*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Or+22>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c4     <main.main_Or+24>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551c2` and is now `0x5555555551c4`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 381, line 116: `call Nand`

*the third gate makes OR*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <main.main_Or+24>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c9    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c9`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551c4` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `c9 51 55 55 55 55 00 00`. As a number that is `0x5555555551c9`.

#### Step 149 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c9    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c9    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 71 to 150 of the 381 steps of `gates`.** You find all of them in the extra book [05-gates.pdf](../textbook/steps/05-gates.pdf).

---

[Back to Week 6](WEEK006.md)
