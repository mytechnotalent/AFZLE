# Week 31a: Every Line and Every Step in GDB

This is the second notebook of [Week 31](WEEK031.md), *Comparing and Jumping: If, Else, And, Or and Jumps That Cost Nothing*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 30a](../WEEK030/WEEK030a.md) has stopped. There you also find the source code of `health`, and the way into `gdb`.

#### Step 10 of 18, line 66: `call printf wrt ..plt`

*show the chosen line*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Show+2>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555173
(gdb) continue
(gdb) info registers
* rax 0xc                12                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555173     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xc`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffea58` and is now `0x0`. `rsi` was `0x7fffffffea48` and is now `0x3`. `rdi` was `0x555555558023` and is now `0x7fffffffe730`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 18, line 68: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555175     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 12 (in hex `0xc`).
- **Registers:**  `rax` was `0xc` and is now `0x0`. `rip` was `0x555555555173` and is now `0x555555555175`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 18, line 69: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe918     0x7fffffffe918       * rip    0x555555555179     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe918:    0x00007ffff7c2a601    0x00007fffffffea00
0x7fffffffe928:    0x00007fffffffea48    0x00000001f7fc0000
0x7fffffffe938:    0x0000555555555140    0x00007fffffffe980
0x7fffffffe948:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe910`. The processor calculates 0x7fffffffe910 + 8 = 0x7fffffffe918 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe910` and is now `0x7fffffffe918`. `rip` was `0x555555555175` and is now `0x555555555179`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 13 of 18, line 70: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe920     0x7fffffffe920       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
0x7fffffffe950:    0x0000000000000000    0xabb368964413a039
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe918` and is now `0x7fffffffe920`. `rip` was `0x555555555179` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe918`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+12
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 14 of 18, line 53: `jle .main_Defeated`

*branch if nothing is left*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Ask+3>:    jle    0x555555555165 <main.main_Defeated>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555165     <main.main_Defeated>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Defeated`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555165`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 18, line 63: `lea rdi, [Text_Defeated]`

*load address of the bad line*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Defeated>:    lea    rdi,[rip+0x2ea4]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516c     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Defeated`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`48 8d 3d a4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `SF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+17
(gdb) continue
(gdb) set $eflags ^= 0x80
```

#### Step 16 of 18, line 55: `jl .main_Careful`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x555555555151 <main.main_Ask+8>:    jl     0x55555555515c <main.main_Careful>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555153     <main.main_Fine>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555153`. The instruction is 2 bytes long (`7c 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 18, line 57: `lea rdi, [Text_Fine]`

*load address of the good line*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Fine>:    lea    rdi,[rip+0x2ed6]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555515a     <main.main_Fine+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Text_Fine`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558030`. `rip` was `0x555555555153` and is now `0x55555555515a`. The instruction is 7 bytes long (`48 8d 3d d6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 18, line 58: `jmp .main_Show`

*skip the other parts*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Fine+7>:    jmp    0x55555555516c <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516c     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555516c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `shield.asm`: the source code

```nasm
;
; FILE: shield.asm
;
; DESCRIPTION:
; Subtracts damage, but never goes below 0.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the health after a hit to Linux.
;
; @details Without the jump the result would be -15.
;
; @param   None
; @retval  eax  the health
;
main:
.main_Start:
  mov       eax, 20                                             ; load the health
  sub       eax, 35                                             ; subtract the damage
  jns       .main_Done                                          ; branch if it is not below 0
  mov       eax, 0                                              ; stop at 0
.main_Done:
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
| 12       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`                                                   | The function `main` begins here. What it does: Gives the health after a hit to Linux. |
| 29       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 20`                                             | It puts the number 20 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `sub eax, 35`                                             | It subtracts the number 35 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `jns .main_Done`                                          | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.main_Done`. If no, it simply goes on with the next line. |
| 33       | `mov eax, 0`                                              | It puts the number 0 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `.main_Done:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Done`. |
| 35       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 41       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `shield` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK031
$ nasm -f elf64 shield.asm
$ gcc shield.o -o shield
$ gdb -q ./shield
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x14
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 31 shield
```

#### Step 1 of 5, line 30: `mov eax, 20`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x14
(gdb) stepi
(gdb) info registers
* rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555135     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It puts the number 20 (in hex `0x14`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x14`. `rip` was `0x555555555130` and is now `0x555555555135`. The instruction is 5 bytes long (`b8 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 5, line 31: `sub eax, 35`

*subtract the damage*

```text
(gdb) x/i $rip
=> 0x555555555135 <main+5>:    sub    eax,0x23
(gdb) stepi
(gdb) info registers
* rax 0xfffffff1         4294967281             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555138     <main+8>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** `eax` held 20 (in hex `0x14`). The processor calculates 20 − 35 = -15 and puts the result into `eax`.
- **Registers:**  `rax` was `0x14` and is now `0xfffffff1`. `rip` was `0x555555555135` and is now `0x555555555138`. The instruction is 3 bytes long (`83 e8 23`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 5, line 32: `jns .main_Done`

*branch if it is not below 0*

```text
(gdb) x/i $rip
=> 0x555555555138 <main+8>:    jns    0x55555555513f <main.main_Done>
(gdb) stepi
(gdb) info registers
  rax 0xfffffff1         4294967281             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513a     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It asks the flags: is it true that the result was not below 0? That is so when SF is 0. Right now `SF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555138` and is now `0x55555555513a`. The instruction is 2 bytes long (`79 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 5, line 33: `mov eax, 0`

*stop at 0*

```text
(gdb) x/i $rip
=> 0x55555555513a <main+10>:    mov    eax,0x0
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513f     <main.main_Done>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It puts the number `0` into `eax`. That fills 4 bytes. Before, `eax` held `0xfffffff1` (with a sign that is -15). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xfffffff1` and is now `0x0`. `rip` was `0x55555555513a` and is now `0x55555555513f`. The instruction is 5 bytes long (`b8 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 5, line 35: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555513f <main.main_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x50082970697b358f
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555513f` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `door.asm`: the source code

```nasm
;
; FILE: door.asm
;
; DESCRIPTION:
; A door that asks three questions.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HAS_KEY                       equ 1                             ; 1 if the player has the key
IS_NEAR                       equ 0                             ; 1 if the player is near
LEVER                         equ 1                             ; 1 if the lever was pulled

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Open:
  db        "The door opens.", 10, 0                            ; line for yes
Text_Closed:
  db        "The door stays closed.", 10, 0                     ; line for no

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens if (key and near) or lever.
;
; @details Each question can end the search at once.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Lever:
  mov       eax, LEVER                                          ; load the first bit
  cmp       eax, 0                                              ; was the lever pulled?
  jne       .main_Open                                          ; yes, that is enough
.main_Key:
  mov       eax, HAS_KEY                                        ; load the second bit
  cmp       eax, 0                                              ; is there a key?
  je        .main_Closed                                        ; no, it can't open
.main_Near:
  mov       eax, IS_NEAR                                        ; load the third bit
  cmp       eax, 0                                              ; is the player near?
  je        .main_Closed                                        ; no, it can't open
.main_Open:
  lea       rdi, [Text_Open]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other part
.main_Closed:
  lea       rdi, [Text_Closed]                                  ; load address of the bad line
.main_Show:
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the chosen line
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
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `HAS_KEY equ 1`                                           | It gives a number a name: `HAS_KEY` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `IS_NEAR equ 0`                                           | It gives a number a name: `IS_NEAR` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `LEVER equ 1`                                             | It gives a number a name: `LEVER` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text_Open:`                                              | A name for the memory that follows. In the code, `Text_Open` is the address of its first byte, and `[Text_Open]` is what lies there. |
| 28       | `db "The door opens.", 10, 0`                             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Closed:`                                            | A name for the memory that follows. In the code, `Text_Closed` is the address of its first byte, and `[Text_Closed]` is what lies there. |
| 30       | `db "The door stays closed.", 10, 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `main:`                                                   | The function `main` begins here. What it does: Opens if (key and near) or lever. |
| 47       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 48       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `.main_Lever:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lever`. |
| 50       | `mov eax, LEVER`                                          | It puts the number `LEVER` (that is 1) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 51       | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 52       | `jne .main_Open`                                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Open`. If no, it simply goes on with the next line. |
| 53       | `.main_Key:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Key`. |
| 54       | `mov eax, HAS_KEY`                                        | It puts the number `HAS_KEY` (that is 1) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 55       | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 56       | `je .main_Closed`                                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Closed`. If no, it simply goes on with the next line. |
| 57       | `.main_Near:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Near`. |
| 58       | `mov eax, IS_NEAR`                                        | It puts the number `IS_NEAR` (that is 0) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 59       | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 60       | `je .main_Closed`                                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Closed`. If no, it simply goes on with the next line. |
| 61       | `.main_Open:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 62       | `lea rdi, [Text_Open]`                                    | It works out the address of `Text_Open` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `jmp .main_Show`                                          | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 64       | `.main_Closed:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Closed`. |
| 65       | `lea rdi, [Text_Closed]`                                  | It works out the address of `Text_Closed` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 67       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 69       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 70       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 71       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 72       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 78       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `door` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK031
$ nasm -f elf64 door.asm
$ gcc door.o -o door
$ gdb -q ./door
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 31 door
```

#### Step 1 of 19, line 48: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555144     <main.main_Lever>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** `rsp` held `0x7fffffffe918`. The processor calculates 0x7fffffffe918 − 8 = 0x7fffffffe910 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe918` and is now `0x7fffffffe910`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 19, line 50: `mov eax, LEVER`

*load the first bit*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Lever>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555149     <main.main_Lever+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x1`. `rip` was `0x555555555144` and is now `0x555555555149`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 19, line 51: `cmp eax, 0`

*was the lever pulled?*

```text
(gdb) x/i $rip
=> 0x555555555149 <main.main_Lever+5>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555514c     <main.main_Lever+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 19, line 52: `jne .main_Open`

*yes, that is enough*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Lever+8>:    jne    0x555555555162 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555162     <main.main_Open>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Open`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 19, line 62: `lea rdi, [Text_Open]`

*load address of the good line*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Open>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555169     <main.main_Open+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Open`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 19, line 63: `jmp .main_Show`

*skip the other part*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Open+7>:    jmp    0x555555555172 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555172     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555169` and is now `0x555555555172`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 19, line 67: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Show>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555174     <main.main_Show+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 19, line 68: `call printf wrt ..plt`

*show the chosen line*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Show+2>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555179
(gdb) continue
(gdb) info registers
* rax 0x10               16                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555179     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x10               16                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x10`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffea58` and is now `0x0`. `rsi` was `0x7fffffffea48` and is now `0x7fffffffe760`. `rdi` was `0x555555558010` and is now `0x7fffffffe730`. `r8` was `0x7ffff7e12680` and is now `0x10`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555174` and is now `0x555555555179`. The instruction is 5 bytes long (`e8 b7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 19, line 70: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555517b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x10               16                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 19, line 71: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe918     0x7fffffffe918       * rip    0x55555555517f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x10               16                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe918:    0x00007ffff7c2a601    0x00007fffffffea00
0x7fffffffe928:    0x00007fffffffea48    0x00000001f7fc0000
0x7fffffffe938:    0x0000555555555140    0x00007fffffffe980
0x7fffffffe948:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** `rsp` held `0x7fffffffe910`. The processor calculates 0x7fffffffe910 + 8 = 0x7fffffffe918 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe910` and is now `0x7fffffffe918`. `rip` was `0x55555555517b` and is now `0x55555555517f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 11 of 19, line 72: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe920     0x7fffffffe920       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x10               16                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
0x7fffffffe950:    0x0000000000000000    0x51247d7cceaa2795
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe918` and is now `0x7fffffffe920`. `rip` was `0x55555555517f` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe918`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+12
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 12 of 19, line 52: `jne .main_Open`

*yes, that is enough*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Lever+8>:    jne    0x555555555162 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555514e     <main.main_Key>     gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x55555555514e`. The instruction is 2 bytes long (`75 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 19, line 54: `mov eax, HAS_KEY`

*load the second bit*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Key>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555153     <main.main_Key+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555153`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 19, line 55: `cmp eax, 0`

*is there a key?*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Key+5>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555156     <main.main_Key+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555153` and is now `0x555555555156`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 19, line 56: `je .main_Closed`

*no, it can't open*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Key+8>:    je     0x55555555516b <main.main_Closed>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555158     <main.main_Near>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 19, line 58: `mov eax, IS_NEAR`

*load the third bit*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Near>:    mov    eax,0x0
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555515d     <main.main_Near+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It puts the number `0` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555158` and is now `0x55555555515d`. The instruction is 5 bytes long (`b8 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 19, line 59: `cmp eax, 0`

*is the player near?*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Near+5>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555160     <main.main_Near+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 19, line 60: `je .main_Closed`

*no, it can't open*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Near+8>:    je     0x55555555516b <main.main_Closed>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516b     <main.main_Closed>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Closed`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555160` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 19, line 65: `lea rdi, [Text_Closed]`

*load address of the bad line*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Closed>:    lea    rdi,[rip+0x2eaf]        # 0x555555558021
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558021     93824992247841         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555172     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/41xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x555555558018:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x555555558020:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x555555558028:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x555555558030:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x555555558038:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558021` goes into `rdi`. This is the address of `Text_Closed`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558021`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 3d af 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `nojump.asm`: the source code

```nasm
;
; FILE: nojump.asm
;
; DESCRIPTION:
; Chooses the larger number without a jump.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the larger one of two numbers to Linux.
;
; @details cmovl copies only if the comparison said less.
;
; @param   None
; @retval  eax  the larger number
;
main:
.main_Start:
  mov       eax, 12                                             ; load the first number
  mov       ecx, 30                                             ; load the second number
  cmp       eax, ecx                                            ; compare both numbers
  cmovl     eax, ecx                                            ; copy the second one if larger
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
| 12       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`                                                   | The function `main` begins here. What it does: Gives the larger one of two numbers to Linux. |
| 29       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 12`                                             | It puts the number 12 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 30`                                             | It puts the number 30 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `cmp eax, ecx`                                            | It compares the number in `eax` (4 bytes) with the number in `ecx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 33       | `cmovl eax, ecx`                                          | It copies the number in `ecx` into `eax`, but only if the first number was less than the second, with a sign (SF and OF are different). If not, `eax` keeps its number. There is no jump. No flag changes. |
| 34       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 40       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `nojump` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK031
$ nasm -f elf64 nojump.asm
$ gcc nojump.o -o nojump
$ gdb -q ./nojump
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0xc
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 31 nojump
```

#### Step 1 of 5, line 30: `mov eax, 12`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555135     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It puts the number 12 (in hex `0xc`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0xc`. `rip` was `0x555555555130` and is now `0x555555555135`. The instruction is 5 bytes long (`b8 0c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 5, line 31: `mov ecx, 30`

*load the second number*

```text
(gdb) x/i $rip
=> 0x555555555135 <main+5>:    mov    ecx,0x1e
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x1e               30                     r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513a     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It puts the number 30 (in hex `0x1e`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557df8`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557df8` and is now `0x1e`. `rip` was `0x555555555135` and is now `0x55555555513a`. The instruction is 5 bytes long (`b9 1e 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 5, line 32: `cmp eax, ecx`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x55555555513a <main+10>:    cmp    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1e               30                     r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513c     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** `cmp` compares `eax`, which holds 12 (in hex `0xc`), with `ecx`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 12 − 30 = -18. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555513a` and is now `0x55555555513c`. The instruction is 2 bytes long (`39 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 5, line 33: `cmovl eax, ecx`

*copy the second one if larger*

```text
(gdb) x/i $rip
=> 0x55555555513c <main+12>:    cmovl  eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1e               30                     r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513f     <main+15>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. The answer is yes, so it copies 30 (in hex `0x1e`) from `ecx` into `eax`.
- **Registers:**  `rax` was `0xc` and is now `0x1e`. `rip` was `0x55555555513c` and is now `0x55555555513f`. The instruction is 3 bytes long (`0f 4c c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 5, line 34: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555513f <main+15>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1e               30                     r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xec7253e828619edf
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555513f` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 10 to 18 of the 18 steps of `health`.** You find all of them in the extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf).

---

## More Programs

The extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf) shows the steps of the other programs of this chapter, too: `between` (8), `broken` (6), `fall` (6), `fixed` (7), `gaps` (7), `largest` (11), `leap` (18), `order` (6), `path` (10), `screen` (10).

[Back to Week 31](WEEK031.md)
