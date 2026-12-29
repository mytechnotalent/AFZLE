# Week 37a: Every Line and Every Step in GDB

This is the second notebook of [Week 37](WEEK037.md), *Frames: The Chain, Pointers to Local Variables and Buffer Overflow*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 36a](../WEEK036/WEEK036a.md) has stopped. There you also find the source code of `chain`, and the way into `gdb`.

#### Step 19 of 54, line 52: `sub rdx, rbx`

*how far below is this one?*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show_Chain.Show_Chain_Next+10>:    sub    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe950     140737488349520        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x70               112                    r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555515d     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rdx` held `0x7fffffffe9c0`. `rbx` holds `0x7fffffffe950`. The processor calculates 0x7fffffffe9c0 − 0x7fffffffe950 = 112 and puts the result into `rdx`.
- **Registers:**  `rdx` was `0x7fffffffe9c0` and is now `0x70`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`48 29 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 54, line 53: `mov esi, r13d`

*load its number*

```text
(gdb) x/i $rip
=> 0x55555555515d <Show_Chain.Show_Chain_Next+13>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe950     140737488349520        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x70               112                    r12 0x7fffffffe9c0     140737488349632        es     0x0                0
* rsi 0x3                3                      r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555160     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is `3`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x3`. `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 54, line 54: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555160 <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe950     140737488349520        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x70               112                    r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x3                3                      r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555162     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 54, line 55: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555162 <Show_Chain.Show_Chain_Next+18>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x2d               45                   * r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe950     140737488349520      * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
* rsi 0x7fffffffe790     140737488349072        r13 0x3                3                      fs     0x0                0
* rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555167     <Show_Chain.Show_Ch…   gs_base 0x0                0
* r8  0x2d               45                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 45 (in hex `0x2d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2d`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x70` and is now `0x0`. `rsi` was `0x3` and is now `0x7fffffffe790`. `rdi` was `0x555555558010` and is now `0x7fffffffe760`. `r8` was `0x7ffff7e12680` and is now `0x2d`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`e8 c9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 54, line 56: `mov rbx, [rbx]`

*go to the frame of the caller*

```text
(gdb) x/i $rip
=> 0x555555555167 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7fffffffe950
0x7fffffffe950:    0x80    0xe9    0xff    0xff    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
* rbx 0x7fffffffe980     140737488349568        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe790     140737488349072        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555516a     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x2d               45                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/8xb 0x7fffffffe950
0x7fffffffe950:    0x80    0xe9    0xff    0xff    0xff    0x7f    0x00    0x00
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffffffe950`. That is the address: `0x7fffffffe950`. It copies 8 bytes from the memory at `[rbx]` into `rbx`. The number is `0x7fffffffe980`. Before, `rbx` held `0x7fffffffe950`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7fffffffe950` and is now `0x7fffffffe980`. `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe950`: `80 e9 ff ff ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7fffffffe980`.

#### Step 24 of 54, line 57: `dec r13d`

*it has a smaller number*

```text
(gdb) x/i $rip
=> 0x55555555516a <Show_Chain.Show_Chain_Next+26>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe980     140737488349568        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe790     140737488349072      * r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555516d     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x2d               45                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r13d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r13` was `0x3` and is now `0x2`. `rip` was `0x55555555516a` and is now `0x55555555516d`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 54, line 58: `jnz .Show_Chain_Next`

*repeat for all three*

```text
(gdb) x/i $rip
=> 0x55555555516d <Show_Chain.Show_Chain_Next+29>:    jne    0x555555555150 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe980     140737488349568        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe790     140737488349072        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555150     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x2d               45                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Chain_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555516d` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 54, line 50: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555150 <Show_Chain.Show_Chain_Next>:    lea    rdi,[rip+0x2eb9]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe980     140737488349568        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe790     140737488349072        r13 0x2                2                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555157     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x2d               45                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe760` and is now `0x555555558010`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 3d b9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 54, line 51: `mov rdx, r12`

*load the first frame*

```text
(gdb) x/i $rip
=> 0x555555555157 <Show_Chain.Show_Chain_Next+7>:    mov    rdx,r12
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe980     140737488349568        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x7fffffffe9c0     140737488349632        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe790     140737488349072        r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555515a     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x2d               45                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rdx`. The number is `0x7fffffffe9c0`. Before, `rdx` held `0`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x7fffffffe9c0`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`4c 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 54, line 52: `sub rdx, rbx`

*how far below is this one?*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show_Chain.Show_Chain_Next+10>:    sub    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe980     140737488349568        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x40               64                     r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe790     140737488349072        r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555515d     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x2d               45                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rdx` held `0x7fffffffe9c0`. `rbx` holds `0x7fffffffe980`. The processor calculates 0x7fffffffe9c0 − 0x7fffffffe980 = 64 and puts the result into `rdx`.
- **Registers:**  `rdx` was `0x7fffffffe9c0` and is now `0x40`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`48 29 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 54, line 53: `mov esi, r13d`

*load its number*

```text
(gdb) x/i $rip
=> 0x55555555515d <Show_Chain.Show_Chain_Next+13>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe980     140737488349568        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x40               64                     r12 0x7fffffffe9c0     140737488349632        es     0x0                0
* rsi 0x2                2                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555160     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x2d               45                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is `2`. Before, `esi` held `0xffffe790` (with a sign that is -6256). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe790` and is now `0x2`. `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 54, line 54: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555160 <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe980     140737488349568        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x40               64                     r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x2                2                      r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555162     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x2d               45                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 45 (in hex `0x2d`).
- **Registers:**  `rax` was `0x2d` and is now `0x0`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 54, line 55: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555162 <Show_Chain.Show_Chain_Next+18>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe980     140737488349568      * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
* rsi 0x7fffffffe791     140737488349073        r13 0x2                2                      fs     0x0                0
* rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555167     <Show_Chain.Show_Ch…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 44 (in hex `0x2c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2c`. `rdx` was `0x40` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe791`. `rdi` was `0x555555558010` and is now `0x7fffffffe760`. `r8` was `0x2d` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`e8 c9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 54, line 56: `mov rbx, [rbx]`

*go to the frame of the caller*

```text
(gdb) x/i $rip
=> 0x555555555167 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7fffffffe980
0x7fffffffe980:    0xc0    0xe9    0xff    0xff    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
* rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555516a     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/8xb 0x7fffffffe980
0x7fffffffe980:    0xc0    0xe9    0xff    0xff    0xff    0x7f    0x00    0x00
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffffffe980`. That is the address: `0x7fffffffe980`. It copies 8 bytes from the memory at `[rbx]` into `rbx`. The number is `0x7fffffffe9c0`. Before, `rbx` held `0x7fffffffe980`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7fffffffe980` and is now `0x7fffffffe9c0`. `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe980`: `c0 e9 ff ff ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7fffffffe9c0`.

#### Step 33 of 54, line 57: `dec r13d`

*it has a smaller number*

```text
(gdb) x/i $rip
=> 0x55555555516a <Show_Chain.Show_Chain_Next+26>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555516d     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r13d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r13` was `0x2` and is now `0x1`. `rip` was `0x55555555516a` and is now `0x55555555516d`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 54, line 58: `jnz .Show_Chain_Next`

*repeat for all three*

```text
(gdb) x/i $rip
=> 0x55555555516d <Show_Chain.Show_Chain_Next+29>:    jne    0x555555555150 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555150     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Chain_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555516d` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 54, line 50: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555150 <Show_Chain.Show_Chain_Next>:    lea    rdi,[rip+0x2eb9]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555157     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe760` and is now `0x555555558010`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 3d b9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 54, line 51: `mov rdx, r12`

*load the first frame*

```text
(gdb) x/i $rip
=> 0x555555555157 <Show_Chain.Show_Chain_Next+7>:    mov    rdx,r12
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x7fffffffe9c0     140737488349632        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555515a     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rdx`. The number is `0x7fffffffe9c0`. Before, `rdx` held `0`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x7fffffffe9c0`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`4c 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 54, line 52: `sub rdx, rbx`

*how far below is this one?*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show_Chain.Show_Chain_Next+10>:    sub    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555515d     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rdx` held `0x7fffffffe9c0`. `rbx` holds `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 − 0x7fffffffe9c0 = 0 and puts the result into `rdx`.
- **Registers:**  `rdx` was `0x7fffffffe9c0` and is now `0x0`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`48 29 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 54, line 53: `mov esi, r13d`

*load its number*

```text
(gdb) x/i $rip
=> 0x55555555515d <Show_Chain.Show_Chain_Next+13>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555160     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is `1`. Before, `esi` held `0xffffe791` (with a sign that is -6255). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe791` and is now `0x1`. `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 54, line 54: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555160 <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555162     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 44 (in hex `0x2c`).
- **Registers:**  `rax` was `0x2c` and is now `0x0`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 54, line 55: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555162 <Show_Chain.Show_Chain_Next+18>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
* rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555167     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 43 (in hex `0x2b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2b`. `rsi` was `0x1` and is now `0x7fffffffe791`. `rdi` was `0x555555558010` and is now `0x7fffffffe760`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`e8 c9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 54, line 56: `mov rbx, [rbx]`

*go to the frame of the caller*

```text
(gdb) x/i $rip
=> 0x555555555167 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7fffffffe9c0
0x7fffffffe9c0:    0x70    0xea    0xff    0xff    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
* rbx 0x7fffffffea70     140737488349808        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555516a     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/8xb 0x7fffffffe9c0
0x7fffffffe9c0:    0x70    0xea    0xff    0xff    0xff    0x7f    0x00    0x00
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffffffe9c0`. That is the address: `0x7fffffffe9c0`. It copies 8 bytes from the memory at `[rbx]` into `rbx`. The number is `0x7fffffffea70`. Before, `rbx` held `0x7fffffffe9c0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7fffffffe9c0` and is now `0x7fffffffea70`. `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9c0`: `70 ea ff ff ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7fffffffea70`.

#### Step 42 of 54, line 57: `dec r13d`

*it has a smaller number*

```text
(gdb) x/i $rip
=> 0x55555555516a <Show_Chain.Show_Chain_Next+26>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffea70     140737488349808        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073      * r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555516d     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r13d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x55555555516a` and is now `0x55555555516d`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 54, line 58: `jnz .Show_Chain_Next`

*repeat for all three*

```text
(gdb) x/i $rip
=> 0x55555555516d <Show_Chain.Show_Chain_Next+29>:    jne    0x555555555150 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffea70     140737488349808        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555516f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516d` and is now `0x55555555516f`. The instruction is 2 bytes long (`75 e1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 54, line 60: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555516f <Show_Chain.Show_Chain_Pop_Registers>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffea70     140737488349808        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x555555555171     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000000000000000    0x00007fffffffe980
0x7fffffffe958:    0x0000555555555181    0x0000000001a00000
0x7fffffffe968:    0x0000000001a00000    0x0000000000008000
0x7fffffffe978:    0x00007fffffffe9a8    0x00007fffffffe9c0
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe940` becomes `0x7fffffffe948`.
- **Registers:**  `rsp` was `0x7fffffffe940` and is now `0x7fffffffe948`. `r13` was `0x0` and is now `0x1`. `rip` was `0x55555555516f` and is now `0x555555555171`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe940`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 54, line 61: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555171 <Show_Chain.Show_Chain_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555172     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
0x7fffffffe980:    0x00007fffffffe9c0    0x0000555555555195
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe948` becomes `0x7fffffffe950`.
- **Registers:**  `rbx` was `0x7fffffffea70` and is now `0x0`. `rsp` was `0x7fffffffe948` and is now `0x7fffffffe950`. `rip` was `0x555555555171` and is now `0x555555555172`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe948`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 54, line 62: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x555555555172 <Show_Chain.Show_Chain_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555173     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x0000555555555181    0x0000000001a00000
0x7fffffffe968:    0x0000000001a00000    0x0000000000008000
0x7fffffffe978:    0x00007fffffffe9a8    0x00007fffffffe9c0
0x7fffffffe988:    0x0000555555555195    0x0000000000000000
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffe980`. Then `rsp` becomes 8 larger: `0x7fffffffe950` becomes `0x7fffffffe958`.
- **Registers:**  `rbp` was `0x7fffffffe950` and is now `0x7fffffffe980`. `rsp` was `0x7fffffffe950` and is now `0x7fffffffe958`. `rip` was `0x555555555172` and is now `0x555555555173`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe950`. There stood `80 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 54, line 63: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_Chain.Show_Chain_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555181     <Middle.Middle_Pop_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
0x7fffffffe980:    0x00007fffffffe9c0    0x0000555555555195
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555181`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe960`. `rip` was `0x555555555173` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe958`. There stood `81 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 48 of 54, line 81: `leave`

*release the room and pop rbp*

```text
(gdb) x/i $rip
=> 0x555555555181 <Middle.Middle_Pop_Registers>:    leave
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555182     <Middle.Middle_Pop_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555195    0x0000000000000000
0x7fffffffe998:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a8:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x00007fffffffea70
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It takes the frame down in two moves. First `rsp` gets the number of `rbp`, so all places of this function are given back. Then the old `rbp` is taken from the stack.
- **Registers:**  `rbp` was `0x7fffffffe980` and is now `0x7fffffffe9c0`. `rsp` was `0x7fffffffe960` and is now `0x7fffffffe988`. `rip` was `0x555555555181` and is now `0x555555555182`. The instruction is 1 byte long (`c9`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the 8 bytes at `0x7fffffffe980`, where `rbp` pointed: `c0 e9 ff ff ff 7f 00 00`. That is the old `rbp`.

#### Step 49 of 54, line 82: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555182 <Middle.Middle_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555195     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x00007fffffffea70    0x00007ffff7c2a601
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555195`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555182` and is now `0x555555555195`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `95 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 54, line 102: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555197     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x00007fffffffea70    0x00007ffff7c2a601
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 43 (in hex `0x2b`).
- **Registers:**  `rax` was `0x2b` and is now `0x0`. `rip` was `0x555555555195` and is now `0x555555555197`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 54, line 103: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555519b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x00007fffffffea70
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555183    0x00007fffffffea30
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 40 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe9b8`. `rip` was `0x555555555197` and is now `0x55555555519b`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 52 of 54, line 104: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519b <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffea70    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555183
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0x7fffffffe9c0` and is now `0x7fffffffeaf8`. `rip` was `0x55555555519b` and is now `0x55555555519d`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 54, line 105: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Pop_Registers+8>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555519e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555183    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffea70`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbp` was `0x7fffffffe9c0` and is now `0x7fffffffea70`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555519d` and is now `0x55555555519e`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `70 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 54 of 54, line 106: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555519e <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555183
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x2cc8d1548f7005d4
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555519e` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `trample.asm`: the source code

```nasm
;
; FILE: trample.asm
;
; DESCRIPTION:
; A list that grows over its neighbor.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; numbers to write, room is for 4

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "door before %d, door after %d", 10, 0              ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes five numbers into a list with room for four.
;
; @details The list lies at rbp-32, and the door behind it at rbp-16.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 32                                             ; room for the frame
.main_Prepare:
  mov       dword [rbp-16], 0                                   ; the door is closed
  mov       eax, [rbp-16]                                       ; load the door
  mov       [rbp-12], eax                                       ; remember how it was
  mov       ecx, 0                                              ; begin with the first place
.main_Next:
  mov       dword [rbp-32+rcx*4], 1                             ; write one number
  inc       ecx                                                 ; go to the next place
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all numbers
.main_Show:
  mov       esi, [rbp-12]                                       ; load the door from before
  mov       edx, [rbp-16]                                       ; load the door from now
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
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
| 18       | `COUNT equ 5`                                             | It gives a number a name: `COUNT` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "door before %d, door after %d", 10, 0`               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                                                   | The function `main` begins here. What it does: Writes five numbers into a list with room for four. |
| 43       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbp`                                                | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `mov rbp, rsp`                                            | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 46       | `sub rsp, 32`                                             | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `.main_Prepare:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Prepare`. |
| 48       | `mov dword [rbp-16], 0`                                   | It copies the number 0 into the memory at the address in `rbp` minus 16 (4 bytes). The old number there is gone. No flag changes. |
| 49       | `mov eax, [rbp-16]`                                       | It goes to the memory at the address in `rbp` minus 16, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 50       | `mov [rbp-12], eax`                                       | It copies the number in `eax` into the memory at the address in `rbp` minus 12 (4 bytes). The old number there is gone. No flag changes. |
| 51       | `mov ecx, 0`                                              | It puts the number 0 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 52       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 53       | `mov dword [rbp-32+rcx*4], 1`                             | It copies the number 1 into the memory at the address in `rbp` minus 32 plus `rcx` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 54       | `inc ecx`                                                 | It adds 1 to `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 55       | `cmp ecx, COUNT`                                          | It compares the number in `ecx` (4 bytes) with the number `COUNT` (that is 5). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 56       | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 57       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 58       | `mov esi, [rbp-12]`                                       | It goes to the memory at the address in `rbp` minus 12, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 59       | `mov edx, [rbp-16]`                                       | It goes to the memory at the address in `rbp` minus 16, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 62       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 64       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 65       | `mov rsp, rbp`                                            | It copies the number in `rbp` into `rsp`. `rbp` keeps its number, the old number in `rsp` is gone. No flag changes. |
| 66       | `pop rbp`                                                 | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 67       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 73       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `trample` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK037
$ nasm -f elf64 trample.asm
$ gcc trample.o -o trample
$ gdb -q ./trample
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbp
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 37 trample
```

#### Step 1 of 36, line 44: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0x7fffffffea60` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `60 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea60`.

#### Step 2 of 36, line 45: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe9b0`. Before, `rbp` held `0x7fffffffea60`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffea60` and is now `0x7fffffffe9b0`. `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 36, line 46: `sub rsp, 32`

*room for the frame*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555148     <main.main_Prepare>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 − 32 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe990`. `rip` was `0x555555555144` and is now `0x555555555148`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 36, line 48: `mov dword [rbp-16], 0`

*the door is closed*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Prepare>:    mov    DWORD PTR [rbp-0x10],0x0
(gdb) x/4xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514f     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0`. It calculates `rbp-0x10` and gets `0x7fffffffe9a0`. It puts the number `0` into the memory at `[rbp-16]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514f`. The instruction is 7 bytes long (`c7 45 f0 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7fffffffe9a0`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 5 of 36, line 49: `mov eax, [rbp-16]`

*load the door*

```text
(gdb) x/i $rip
=> 0x55555555514f <main.main_Prepare+7>:    mov    eax,DWORD PTR [rbp-0x10]
(gdb) x/4xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555152     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0`. It calculates `rbp-0x10` and gets `0x7fffffffe9a0`. It copies 4 bytes from the memory at `[rbp-16]` into `eax`. The number is `0`. Before, `eax` held `0xf7e19de8`. That old number is gone now. The memory at `[rbp-16]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`8b 45 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9a0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 6 of 36, line 50: `mov [rbp-12], eax`

*remember how it was*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Prepare+10>:    mov    DWORD PTR [rbp-0xc],eax
(gdb) x/4xb 0x7fffffffe9a4
0x7fffffffe9a4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe9a4
0x7fffffffe9a4:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0`. It calculates `rbp-0xc` and gets `0x7fffffffe9a4`. It copies 4 bytes from `eax` into the memory at `[rbp-12]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`89 45 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7fffffffe9a4`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 7 of 36, line 51: `mov ecx, 0`

*begin with the first place*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Prepare+13>:    mov    ecx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557dc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x0`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`b9 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 36, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x7fffffffe990
0x7fffffffe990:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555162     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe990
0x7fffffffe990:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0` and `rcx` holds `0`. It calculates `rbp+rcx*4-0x20` and gets `0x7fffffffe990`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555162`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe990` were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 9 of 36, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555164     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x555555555162` and is now `0x555555555164`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 36, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555167     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 36, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+13>:    jl     0x55555555515a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555167` and is now `0x55555555515a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 36, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x7fffffffe994
0x7fffffffe994:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555162     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe994
0x7fffffffe994:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0` and `rcx` holds `1`. It calculates `rbp+rcx*4-0x20` and gets `0x7fffffffe994`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555162`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe994` were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 13 of 36, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555164     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x555555555162` and is now `0x555555555164`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 36, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555167     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `2`, with the number `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 36, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+13>:    jl     0x55555555515a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555167` and is now `0x55555555515a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 36, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555162     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000000000001
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0` and `rcx` holds `2`. It calculates `rbp+rcx*4-0x20` and gets `0x7fffffffe998`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555162`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe998` were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 17 of 36, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555164     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000000000001
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x2` and is now `0x3`. `rip` was `0x555555555162` and is now `0x555555555164`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 36, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555167     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000000000001
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `3`, with the number `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 36, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+13>:    jl     0x55555555515a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000000000001
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555167` and is now `0x55555555515a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 36, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555162     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0` and `rcx` holds `3`. It calculates `rbp+rcx*4-0x20` and gets `0x7fffffffe99c`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555162`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe99c` were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 21 of 36, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555164     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x3` and is now `0x4`. `rip` was `0x555555555162` and is now `0x555555555164`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 36, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555167     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `4`, with the number `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 36, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+13>:    jl     0x55555555515a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555167` and is now `0x55555555515a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 36, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555162     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0` and `rcx` holds `4`. It calculates `rbp+rcx*4-0x20` and gets `0x7fffffffe9a0`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555162`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe9a0` were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 25 of 36, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555164     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rcx` was `0x4` and is now `0x5`. `rip` was `0x555555555162` and is now `0x555555555164`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 36, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555167     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `5`, with the number `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 36, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+13>:    jl     0x55555555515a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555169     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`7c f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 36, line 58: `mov esi, [rbp-12]`

*load the door from before*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Show>:    mov    esi,DWORD PTR [rbp-0xc]
(gdb) x/4xb 0x7fffffffe9a4
0x7fffffffe9a4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <main.main_Show+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe9a4
0x7fffffffe9a4:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0`. It calculates `rbp-0xc` and gets `0x7fffffffe9a4`. It copies 4 bytes from the memory at `[rbp-12]` into `esi`. The number is `0`. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. The memory at `[rbp-12]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`8b 75 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9a4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 29 of 36, line 59: `mov edx, [rbp-16]`

*load the door from now*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Show+3>:    mov    edx,DWORD PTR [rbp-0x10]
(gdb) x/4xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516f     <main.main_Show+6>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9b0`. It calculates `rbp-0x10` and gets `0x7fffffffe9a0`. It copies 4 bytes from the memory at `[rbp-16]` into `edx`. The number is `1`. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. The memory at `[rbp-16]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x1`. `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`8b 55 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9a0`: `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 30 of 36, line 60: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Show+6>:    lea    rdi,[rip+0x2e9a]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <main.main_Show+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 3d 9a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 36, line 61: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Show+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555178     <main.main_Show+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 36, line 62: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555178 <main.main_Show+15>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555517d
(gdb) continue
(gdb) info registers
* rax 0x1c               28                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517d     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x1c               28                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1c`. `rcx` was `0x5` and is now `0x0`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e0`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r8` was `0x7ffff7e12680` and is now `0x1c`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 b3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 36, line 64: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1c               28                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000100000001    0x0000000100000001
0x7fffffffe9a0:    0x0000000000000001    0x0000000000000000
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 28 (in hex `0x1c`).
- **Registers:**  `rax` was `0x1c` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 36, line 65: `mov rsp, rbp`

*release the room*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Pop_Registers+2>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9b0     0x7fffffffe9b0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555182     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1c               28                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007fffffffea60    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is `0x7fffffffe9b0`. Before, `rsp` held `0x7fffffffe990`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe9b0`. `rip` was `0x55555555517f` and is now `0x555555555182`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 35 of 36, line 66: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x555555555182 <main.main_Pop_Registers+5>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555183     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1c               28                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffea60`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbp` was `0x7fffffffe9b0` and is now `0x7fffffffea60`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555182` and is now `0x555555555183`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `60 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 36 of 36, line 67: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x1c               28                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x6cdb8035eba75843
(gdb) x/31xb 0x555555558010
0x555555558010:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x555555558018:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555183` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 19 to 54 of the 54 steps of `chain`.** You find all of them in the extra book [26-frames.pdf](../textbook/steps/26-frames.pdf).

---

## More Programs

The extra book [26-frames.pdf](../textbook/steps/26-frames.pdf) shows the steps of the other programs of this chapter, too: `broken` (8), `fixed` (8), `gaps` (10), `order` (8), `route` (22), `swap` (16), `trace` (8).

[Back to Week 37](WEEK037.md)
