# Week 56a: Every Line and Every Step in GDB

This is the second notebook of [Week 56](WEEK056.md), *Trees and Hash Tables: Finding Things Quickly*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 55a](../WEEK055/WEEK055a.md) has stopped. There you also find the source code of `tree`, and the way into `gdb`.

#### Step 11 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x55555555801c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x55555555801c` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Root`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 12 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555188     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555178` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 426, line 75: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555188 <Add_Node.Add_Node_Make>:    mov    edi,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x18               24                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It puts the number 24 (in hex `0x18`) into `edi`. That fills 4 bytes. Before, `edi` held 50 (in hex `0x32`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x32` and is now `0x18`. `rip` was `0x555555555188` and is now `0x55555555518d`. The instruction is 5 bytes long (`bf 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 426, line 76: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x55555555518d <Add_Node.Add_Node_Make+5>:    call   0x555555555050 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x32               50                   * r10 0x20               32                     ss     0x2b               43
* rcx 0x21               33                   * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555192     <Add_Node.Add_Node_…   gs_base 0x0                0
* r8  0x55555557a000     93824992387072       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555559010`. `rcx` was `0x555555557db0` and is now `0x21`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rdi` was `0x18` and is now `0x555555559010`. `r8` was `0x7ffff7e12680` and is now `0x55555557a000`. `r9` was `0x7ffff7e13fa0` and is now `0x7ffff7e12ac8`. `r10` was `0x0` and is now `0x20`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555518d` and is now `0x555555555192`. The instruction is 5 bytes long (`e8 be fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 426, line 77: `mov qword [rax+Node.left], 0`

*nothing on the smaller side*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Node.Add_Node_Make+10>:    mov    QWORD PTR [rax],0x0
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x32               50                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555199     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Text+4056`. It puts the number `0` into the memory at `[rax+Node.left]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555192` and is now `0x555555555199`. The instruction is 7 bytes long (`48 c7 00 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559010` (`Text+4056`): `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 17 of 426, line 78: `mov qword [rax+Node.right], 0`

*nothing on the larger side*

```text
(gdb) x/i $rip
=> 0x555555555199 <Add_Node.Add_Node_Make+17>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555559018
0x555555559018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x32               50                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a1     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559018
0x555555559018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. It calculates `rax+0x8` and gets `0x555555559018`. That is the place that we call `Text+4064`. It puts the number `0` into the memory at `[rax+Node.right]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555199` and is now `0x5555555551a1`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559018` (`Text+4064`): `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 18 of 426, line 79: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Add_Node.Add_Node_Make+25>:    mov    DWORD PTR [rax+0x10],ebx
(gdb) x/4xb 0x555555559020
0x555555559020:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x32               50                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a4     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. It calculates `rax+0x10` and gets `0x555555559020`. That is the place that we call `Text+4072`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 50 (in hex `0x32`). Before, the memory at `[rax+Node.number]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a4`. The instruction is 3 bytes long (`89 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559020` (`Text+4072`) were `00 00 00 00` and are now `32 00 00 00`. The lowest byte stands first. As a number that is 50 (in hex `0x32`).

#### Step 19 of 426, line 80: `mov [r12], rax`

*hang it into the tree*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <Add_Node.Add_Node_Make+28>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x32               50                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Root`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is `0x555555559010`. Before, the memory at `[r12]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a4` and is now `0x5555555551a8`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Root`) were `00 00 00 00 00 00 00 00` and are now `10 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559010`.

#### Step 20 of 426, line 82: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Add_Node.Add_Node_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x32               50                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ac     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x5555555551ac`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 426, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Add_Node.Add_Node_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x32               50                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ae     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x555555558010` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 426, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Add_Node.Add_Node_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x0                0                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551af     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x32` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ae` and is now `0x5555555551af`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 426, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Add_Node.Add_Node_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555521e     <main.main_Next+15>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555521e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551af` and is now `0x55555555521e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `1e 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 426, line 159: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555521e <main.main_Next+15>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555220     <main.main_Next+17>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x55555555521e` and is now `0x555555555220`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 426, line 160: `cmp ebx, 7`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555220 <main.main_Next+17>:    cmp    ebx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555223     <main.main_Next+20>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `7`. Secretly it subtracts: 1 − 7 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555220` and is now `0x555555555223`. The instruction is 3 bytes long (`83 fb 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 426, line 161: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555223 <main.main_Next+20>:    jl     0x55555555520f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520f     <main.main_Next>    gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555223` and is now `0x55555555520f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 426, line 156: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555520f <main.main_Next>:    lea    rax,[rip+0x2e06]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
* rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555216     <main.main_Next+7>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x555555559010` and is now `0x55555555801c`. `rip` was `0x55555555520f` and is now `0x555555555216`. The instruction is 7 bytes long (`48 8d 05 06 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 426, line 157: `mov edi, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555216 <main.main_Next+7>:    mov    edi,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558020
0x555555558020:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555219     <main.main_Next+10>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558020
0x555555558020:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x55555555801c` and `rbx` holds `1`. It calculates `rax+rbx*4` and gets `0x555555558020`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `edi`. The number is 30 (in hex `0x1e`). Before, `edi` held `0x55559010`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x1e`. `rip` was `0x555555555216` and is now `0x555555555219`. The instruction is 3 bytes long (`8b 3c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Numbers+4`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 29 of 426, line 158: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x555555555219 <main.main_Next+10>:    call   0x555555555160 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555521e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555219` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `1e 52 55 55 55 55 00 00`. As a number that is `0x55555555521e`.

#### Step 30 of 426, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555160` and is now `0x555555555161`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 31 of 426, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555161 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000001
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555161` and is now `0x555555555163`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 32 of 426, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555163 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555167     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 33 of 426, line 63: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555167 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555169     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 30 (in hex `0x1e`). Before, `ebx` held `1`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x1` and is now `0x1e`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 426, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x555555555169 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x2ea0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`4c 8d 25 a0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0x555555559010`. Before, `rax` held `0x55555555801c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x55555555801c` and is now `0x555555559010`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Root`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 36 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555178` and is now `0x55555555517a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 426, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x55555555517a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `0x555555559010`. The result `0x555555559010` goes into `r12`. This is the address of `Text+4056`.
- **Registers:**  `r12` was `0x555555558010` and is now `0x555555559010`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 426, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. It calculates `rax+0x10` and gets `0x555555559020`. That is the place that we call `Text+4072`. `cmp` compares `ebx`, which holds 30 (in hex `0x1e`), with the memory at `[rax+Node.number]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 30 − 50 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559020` (`Text+4072`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 40 of 426, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Node.Add_Node_Look+16>:    jl     0x555555555170 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Text+4056`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x555555559010`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559010` (`Text+4056`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 42 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555188     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555178` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 426, line 75: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555188 <Add_Node.Add_Node_Make>:    mov    edi,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x18               24                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It puts the number 24 (in hex `0x18`) into `edi`. That fills 4 bytes. Before, `edi` held 30 (in hex `0x1e`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1e` and is now `0x18`. `rip` was `0x555555555188` and is now `0x55555555518d`. The instruction is 5 bytes long (`bf 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 426, line 76: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x55555555518d <Add_Node.Add_Node_Make+5>:    call   0x555555555050 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
* rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
* rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555192     <Add_Node.Add_Node_…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559030`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555559030`. `rcx` was `0x21` and is now `0x555555559040`. `rsi` was `0x0` and is now `0x7ffff7e12ae8`. `rdi` was `0x18` and is now `0x555555559020`. `r8` was `0x55555557a000` and is now `0x0`. `rip` was `0x55555555518d` and is now `0x555555555192`. The instruction is 5 bytes long (`e8 be fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 426, line 77: `mov qword [rax+Node.left], 0`

*nothing on the smaller side*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Node.Add_Node_Make+10>:    mov    QWORD PTR [rax],0x0
(gdb) x/8xb 0x555555559030
0x555555559030:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555199     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559030
0x555555559030:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559030`. That is the address: `0x555555559030`. That is the place that we call `Text+4088`. It puts the number `0` into the memory at `[rax+Node.left]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555192` and is now `0x555555555199`. The instruction is 7 bytes long (`48 c7 00 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559030` (`Text+4088`): `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 47 of 426, line 78: `mov qword [rax+Node.right], 0`

*nothing on the larger side*

```text
(gdb) x/i $rip
=> 0x555555555199 <Add_Node.Add_Node_Make+17>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555559038
0x555555559038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a1     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559038
0x555555559038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559030`. It calculates `rax+0x8` and gets `0x555555559038`. That is the place that we call `Text+4096`. It puts the number `0` into the memory at `[rax+Node.right]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555199` and is now `0x5555555551a1`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559038` (`Text+4096`): `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 48 of 426, line 79: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Add_Node.Add_Node_Make+25>:    mov    DWORD PTR [rax+0x10],ebx
(gdb) x/4xb 0x555555559040
0x555555559040:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a4     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559040
0x555555559040:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559030`. It calculates `rax+0x10` and gets `0x555555559040`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 30 (in hex `0x1e`). Before, the memory at `[rax+Node.number]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a4`. The instruction is 3 bytes long (`89 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559040` were `00 00 00 00` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 49 of 426, line 80: `mov [r12], rax`

*hang it into the tree*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <Add_Node.Add_Node_Make+28>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559010
0x555555559010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Text+4056`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is `0x555555559030`. Before, the memory at `[r12]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a4` and is now `0x5555555551a8`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559010` (`Text+4056`) were `00 00 00 00 00 00 00 00` and are now `30 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559030`.

#### Step 50 of 426, line 82: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Add_Node.Add_Node_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ac     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000001
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x5555555551ac`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 426, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Add_Node.Add_Node_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ae     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x555555559010` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 426, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Add_Node.Add_Node_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551af     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x1e` and is now `0x1`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ae` and is now `0x5555555551af`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 426, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Add_Node.Add_Node_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555521e     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555521e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551af` and is now `0x55555555521e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `1e 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 54 of 426, line 159: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555521e <main.main_Next+15>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555220     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x55555555521e` and is now `0x555555555220`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 426, line 160: `cmp ebx, 7`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555220 <main.main_Next+17>:    cmp    ebx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555223     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `7`. Secretly it subtracts: 2 − 7 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555220` and is now `0x555555555223`. The instruction is 3 bytes long (`83 fb 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 426, line 161: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555223 <main.main_Next+20>:    jl     0x55555555520f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520f     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555223` and is now `0x55555555520f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 426, line 156: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555520f <main.main_Next>:    lea    rax,[rip+0x2e06]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
* rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555216     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x555555559030` and is now `0x55555555801c`. `rip` was `0x55555555520f` and is now `0x555555555216`. The instruction is 7 bytes long (`48 8d 05 06 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 426, line 157: `mov edi, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555216 <main.main_Next+7>:    mov    edi,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558024
0x555555558024:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555219     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558024
0x555555558024:    0x50    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x55555555801c` and `rbx` holds `2`. It calculates `rax+rbx*4` and gets `0x555555558024`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `edi`. The number is 80 (in hex `0x50`). Before, `edi` held `0x55559020`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555559020` and is now `0x50`. `rip` was `0x555555555216` and is now `0x555555555219`. The instruction is 3 bytes long (`8b 3c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558024` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 59 of 426, line 158: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x555555555219 <main.main_Next+10>:    call   0x555555555160 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555521e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555219` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `1e 52 55 55 55 55 00 00`. As a number that is `0x55555555521e`.

#### Step 60 of 426, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555160` and is now `0x555555555161`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 61 of 426, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555161 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000002
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555161` and is now `0x555555555163`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 62 of 426, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555163 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555167     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 63 of 426, line 63: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555167 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555169     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 80 (in hex `0x50`). Before, `ebx` held `2`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x2` and is now `0x50`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 426, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x555555555169 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x2ea0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`4c 8d 25 a0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0x555555559010`. Before, `rax` held `0x55555555801c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x55555555801c` and is now `0x555555559010`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Root`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 66 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555178` and is now `0x55555555517a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 426, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x55555555517a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `0x555555559010`. The result `0x555555559010` goes into `r12`. This is the address of `Text+4056`.
- **Registers:**  `r12` was `0x555555558010` and is now `0x555555559010`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 426, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. It calculates `rax+0x10` and gets `0x555555559020`. That is the place that we call `Text+4072`. `cmp` compares `ebx`, which holds 80 (in hex `0x50`), with the memory at `[rax+Node.number]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 80 − 50 = 30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559020` (`Text+4072`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 70 of 426, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Node.Add_Node_Look+16>:    jl     0x555555555170 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555182     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555182`. The instruction is 2 bytes long (`7c ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 426, line 72: `lea r12, [rax+Node.right]`

*take the larger side*

```text
(gdb) x/i $rip
=> 0x555555555182 <Add_Node.Add_Node_Look+18>:    lea    r12,[rax+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555186     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `0x555555559010`. The result `0x555555559018` goes into `r12`. This is the address of `Text+4064`.
- **Registers:**  `r12` was `0x555555559010` and is now `0x555555559018`. `rip` was `0x555555555182` and is now `0x555555555186`. The instruction is 4 bytes long (`4c 8d 60 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 426, line 73: `jmp .Add_Node_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x555555555186 <Add_Node.Add_Node_Look+22>:    jmp    0x555555555170 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** This jump asks nothing. It always goes to `.Add_Node_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555559018
0x555555559018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559018
0x555555559018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559018`. That is the address: `0x555555559018`. That is the place that we call `Text+4064`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x555555559010`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559018` (`Text+4064`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 74 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x50               80                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555188     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555178` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 426, line 75: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555188 <Add_Node.Add_Node_Make>:    mov    edi,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x18               24                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It puts the number 24 (in hex `0x18`) into `edi`. That fills 4 bytes. Before, `edi` held 80 (in hex `0x50`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x50` and is now `0x18`. `rip` was `0x555555555188` and is now `0x55555555518d`. The instruction is 5 bytes long (`bf 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 426, line 76: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x55555555518d <Add_Node.Add_Node_Make+5>:    call   0x555555555050 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
* rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555192     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559050`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555559050`. `rcx` was `0x555555559040` and is now `0x555555559060`. `rdi` was `0x18` and is now `0x555555559040`. `rip` was `0x55555555518d` and is now `0x555555555192`. The instruction is 5 bytes long (`e8 be fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 426, line 77: `mov qword [rax+Node.left], 0`

*nothing on the smaller side*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Node.Add_Node_Make+10>:    mov    QWORD PTR [rax],0x0
(gdb) x/8xb 0x555555559050
0x555555559050:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555199     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559050
0x555555559050:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559050`. That is the address: `0x555555559050`. It puts the number `0` into the memory at `[rax+Node.left]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555192` and is now `0x555555555199`. The instruction is 7 bytes long (`48 c7 00 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559050`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 79 of 426, line 78: `mov qword [rax+Node.right], 0`

*nothing on the larger side*

```text
(gdb) x/i $rip
=> 0x555555555199 <Add_Node.Add_Node_Make+17>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555559058
0x555555559058:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a1     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559058
0x555555559058:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559050`. It calculates `rax+0x8` and gets `0x555555559058`. It puts the number `0` into the memory at `[rax+Node.right]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555199` and is now `0x5555555551a1`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559058`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 80 of 426, line 79: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Add_Node.Add_Node_Make+25>:    mov    DWORD PTR [rax+0x10],ebx
(gdb) x/4xb 0x555555559060
0x555555559060:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a4     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559060
0x555555559060:    0x50    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559050`. It calculates `rax+0x10` and gets `0x555555559060`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 80 (in hex `0x50`). Before, the memory at `[rax+Node.number]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a4`. The instruction is 3 bytes long (`89 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559060` were `00 00 00 00` and are now `50 00 00 00`. The lowest byte stands first. As a number that is 80 (in hex `0x50`).

#### Step 81 of 426, line 80: `mov [r12], rax`

*hang it into the tree*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <Add_Node.Add_Node_Make+28>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x555555559018
0x555555559018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559018
0x555555559018:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559018`. That is the address: `0x555555559018`. That is the place that we call `Text+4064`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is `0x555555559050`. Before, the memory at `[r12]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a4` and is now `0x5555555551a8`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559018` (`Text+4064`) were `00 00 00 00 00 00 00 00` and are now `50 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559050`.

#### Step 82 of 426, line 82: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Add_Node.Add_Node_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559018     93824992251928         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ac     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000002
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x5555555551ac`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 83 of 426, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Add_Node.Add_Node_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x50               80                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ae     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000002    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x555555559018` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 84 of 426, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Add_Node.Add_Node_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551af     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x50` and is now `0x2`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ae` and is now `0x5555555551af`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 85 of 426, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Add_Node.Add_Node_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x2                2                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555521e     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555521e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551af` and is now `0x55555555521e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `1e 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 86 of 426, line 159: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555521e <main.main_Next+15>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555220     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x55555555521e` and is now `0x555555555220`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 426, line 160: `cmp ebx, 7`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555220 <main.main_Next+17>:    cmp    ebx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555223     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `7`. Secretly it subtracts: 3 − 7 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555220` and is now `0x555555555223`. The instruction is 3 bytes long (`83 fb 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 426, line 161: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555223 <main.main_Next+20>:    jl     0x55555555520f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520f     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555223` and is now `0x55555555520f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 426, line 156: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555520f <main.main_Next>:    lea    rax,[rip+0x2e06]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
* rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555216     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x555555559050` and is now `0x55555555801c`. `rip` was `0x55555555520f` and is now `0x555555555216`. The instruction is 7 bytes long (`48 8d 05 06 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 426, line 157: `mov edi, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555216 <main.main_Next+7>:    mov    edi,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555219     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558028
0x555555558028:    0x14    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x55555555801c` and `rbx` holds `3`. It calculates `rax+rbx*4` and gets `0x555555558028`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `edi`. The number is 20 (in hex `0x14`). Before, `edi` held `0x55559040`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555559040` and is now `0x14`. `rip` was `0x555555555216` and is now `0x555555555219`. The instruction is 3 bytes long (`8b 3c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Numbers+12`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 91 of 426, line 158: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x555555555219 <main.main_Next+10>:    call   0x555555555160 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555521e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555219` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `1e 52 55 55 55 55 00 00`. As a number that is `0x55555555521e`.

#### Step 92 of 426, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555160` and is now `0x555555555161`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 93 of 426, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555161 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000003
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555161` and is now `0x555555555163`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 94 of 426, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555163 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555167     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 95 of 426, line 63: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555167 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555169     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 20 (in hex `0x14`). Before, `ebx` held `3`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x3` and is now `0x14`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 426, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x555555555169 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x2ea0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`4c 8d 25 a0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0x555555559010`. Before, `rax` held `0x55555555801c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x55555555801c` and is now `0x555555559010`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Root`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 98 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555178` and is now `0x55555555517a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 426, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x55555555517a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `0x555555559010`. The result `0x555555559010` goes into `r12`. This is the address of `Text+4056`.
- **Registers:**  `r12` was `0x555555558010` and is now `0x555555559010`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 426, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. It calculates `rax+0x10` and gets `0x555555559020`. That is the place that we call `Text+4072`. `cmp` compares `ebx`, which holds 20 (in hex `0x14`), with the memory at `[rax+Node.number]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 20 − 50 = -30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559020` (`Text+4072`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 102 of 426, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Node.Add_Node_Look+16>:    jl     0x555555555170 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555559010
0x555555559010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559010
0x555555559010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Text+4056`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0x555555559030`. Before, `rax` held `0x555555559010`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x555555559010` and is now `0x555555559030`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559010` (`Text+4056`): `30 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559030`.

#### Step 104 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0x555555559030`, with the number `0`. Secretly it subtracts: 0x555555559030 − 0 = 0x555555559030. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555178` and is now `0x55555555517a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 426, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x55555555517a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `0x555555559030`. The result `0x555555559030` goes into `r12`. This is the address of `Text+4088`.
- **Registers:**  `r12` was `0x555555559010` and is now `0x555555559030`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 426, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x555555559040
0x555555559040:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559040
0x555555559040:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559030`. It calculates `rax+0x10` and gets `0x555555559040`. `cmp` compares `ebx`, which holds 20 (in hex `0x14`), with the memory at `[rax+Node.number]`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 20 − 30 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559040`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 108 of 426, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Node.Add_Node_Look+16>:    jl     0x555555555170 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555559030
0x555555559030:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559030
0x555555559030:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559030`. That is the address: `0x555555559030`. That is the place that we call `Text+4088`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x555555559030`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x555555559030` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559030` (`Text+4088`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 110 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555188     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555178` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 426, line 75: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555188 <Add_Node.Add_Node_Make>:    mov    edi,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x18               24                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It puts the number 24 (in hex `0x18`) into `edi`. That fills 4 bytes. Before, `edi` held 20 (in hex `0x14`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x14` and is now `0x18`. `rip` was `0x555555555188` and is now `0x55555555518d`. The instruction is 5 bytes long (`bf 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 426, line 76: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x55555555518d <Add_Node.Add_Node_Make+5>:    call   0x555555555050 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
* rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555192     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559070`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555559070`. `rcx` was `0x555555559060` and is now `0x555555559080`. `rdi` was `0x18` and is now `0x555555559060`. `rip` was `0x55555555518d` and is now `0x555555555192`. The instruction is 5 bytes long (`e8 be fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 114 of 426, line 77: `mov qword [rax+Node.left], 0`

*nothing on the smaller side*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Node.Add_Node_Make+10>:    mov    QWORD PTR [rax],0x0
(gdb) x/8xb 0x555555559070
0x555555559070:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555199     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559070
0x555555559070:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559070`. That is the address: `0x555555559070`. It puts the number `0` into the memory at `[rax+Node.left]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555192` and is now `0x555555555199`. The instruction is 7 bytes long (`48 c7 00 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559070`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 115 of 426, line 78: `mov qword [rax+Node.right], 0`

*nothing on the larger side*

```text
(gdb) x/i $rip
=> 0x555555555199 <Add_Node.Add_Node_Make+17>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555559078
0x555555559078:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a1     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559078
0x555555559078:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559070`. It calculates `rax+0x8` and gets `0x555555559078`. It puts the number `0` into the memory at `[rax+Node.right]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555555199` and is now `0x5555555551a1`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559078`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 116 of 426, line 79: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Add_Node.Add_Node_Make+25>:    mov    DWORD PTR [rax+0x10],ebx
(gdb) x/4xb 0x555555559080
0x555555559080:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a4     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559080
0x555555559080:    0x14    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559070`. It calculates `rax+0x10` and gets `0x555555559080`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 20 (in hex `0x14`). Before, the memory at `[rax+Node.number]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a4`. The instruction is 3 bytes long (`89 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559080` were `00 00 00 00` and are now `14 00 00 00`. The lowest byte stands first. As a number that is 20 (in hex `0x14`).

#### Step 117 of 426, line 80: `mov [r12], rax`

*hang it into the tree*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <Add_Node.Add_Node_Make+28>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x555555559030
0x555555559030:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559030
0x555555559030:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559030`. That is the address: `0x555555559030`. That is the place that we call `Text+4088`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is `0x555555559070`. Before, the memory at `[r12]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a4` and is now `0x5555555551a8`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559030` (`Text+4088`) were `00 00 00 00 00 00 00 00` and are now `70 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559070`.

#### Step 118 of 426, line 82: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Add_Node.Add_Node_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ac     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000003
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x5555555551ac`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 119 of 426, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Add_Node.Add_Node_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ae     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000003    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x555555559030` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 120 of 426, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Add_Node.Add_Node_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551af     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x14` and is now `0x3`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ae` and is now `0x5555555551af`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 121 of 426, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Add_Node.Add_Node_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x3                3                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555521e     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555521e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551af` and is now `0x55555555521e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `1e 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 122 of 426, line 159: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555521e <main.main_Next+15>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555220     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x55555555521e` and is now `0x555555555220`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 426, line 160: `cmp ebx, 7`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555220 <main.main_Next+17>:    cmp    ebx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555223     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `7`. Secretly it subtracts: 4 − 7 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555220` and is now `0x555555555223`. The instruction is 3 bytes long (`83 fb 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 426, line 161: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555223 <main.main_Next+20>:    jl     0x55555555520f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520f     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555223` and is now `0x55555555520f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 426, line 156: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555520f <main.main_Next>:    lea    rax,[rip+0x2e06]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
* rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555216     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x555555559070` and is now `0x55555555801c`. `rip` was `0x55555555520f` and is now `0x555555555216`. The instruction is 7 bytes long (`48 8d 05 06 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 426, line 157: `mov edi, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555216 <main.main_Next+7>:    mov    edi,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555219     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x28    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x55555555801c` and `rbx` holds `4`. It calculates `rax+rbx*4` and gets `0x55555555802c`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `edi`. The number is 40 (in hex `0x28`). Before, `edi` held `0x55559060`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555559060` and is now `0x28`. `rip` was `0x555555555216` and is now `0x555555555219`. The instruction is 3 bytes long (`8b 3c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555802c` (`Numbers+16`): `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 127 of 426, line 158: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x555555555219 <main.main_Next+10>:    call   0x555555555160 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555521e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555219` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `1e 52 55 55 55 55 00 00`. As a number that is `0x55555555521e`.

#### Step 128 of 426, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `4` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555160` and is now `0x555555555161`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `04 00 00 00 00 00 00 00`. As a number that is `4`.

#### Step 129 of 426, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555161 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000004
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555161` and is now `0x555555555163`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 130 of 426, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555163 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x4                4                      r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555167     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 131 of 426, line 63: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555167 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555169     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 40 (in hex `0x28`). Before, `ebx` held `4`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x4` and is now `0x28`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 426, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x555555555169 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x2ea0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`4c 8d 25 a0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0x555555559010`. Before, `rax` held `0x55555555801c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x55555555801c` and is now `0x555555559010`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Root`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 134 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555178` and is now `0x55555555517a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 426, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x55555555517a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `0x555555559010`. The result `0x555555559010` goes into `r12`. This is the address of `Text+4056`.
- **Registers:**  `r12` was `0x555555558010` and is now `0x555555559010`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 426, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559020
0x555555559020:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. It calculates `rax+0x10` and gets `0x555555559020`. That is the place that we call `Text+4072`. `cmp` compares `ebx`, which holds 40 (in hex `0x28`), with the memory at `[rax+Node.number]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 40 − 50 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559020` (`Text+4072`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 138 of 426, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Node.Add_Node_Look+16>:    jl     0x555555555170 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555559010
0x555555559010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559010
0x555555559010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Text+4056`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0x555555559030`. Before, `rax` held `0x555555559010`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x555555559010` and is now `0x555555559030`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559010` (`Text+4056`): `30 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559030`.

#### Step 140 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0x555555559030`, with the number `0`. Secretly it subtracts: 0x555555559030 − 0 = 0x555555559030. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559010     93824992251920         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555178` and is now `0x55555555517a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 426, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x55555555517a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `0x555555559030`. The result `0x555555559030` goes into `r12`. This is the address of `Text+4088`.
- **Registers:**  `r12` was `0x555555559010` and is now `0x555555559030`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 426, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x555555559040
0x555555559040:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559040
0x555555559040:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559030`. It calculates `rax+0x10` and gets `0x555555559040`. `cmp` compares `ebx`, which holds 40 (in hex `0x28`), with the memory at `[rax+Node.number]`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 40 − 30 = 10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559040`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 144 of 426, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Node.Add_Node_Look+16>:    jl     0x555555555170 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559030     93824992251952         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555182     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555182`. The instruction is 2 bytes long (`7c ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 426, line 72: `lea r12, [rax+Node.right]`

*take the larger side*

```text
(gdb) x/i $rip
=> 0x555555555182 <Add_Node.Add_Node_Look+18>:    lea    r12,[rax+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555559038     93824992251960         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555186     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `0x555555559030`. The result `0x555555559038` goes into `r12`. This is the address of `Text+4096`.
- **Registers:**  `r12` was `0x555555559030` and is now `0x555555559038`. `rip` was `0x555555555182` and is now `0x555555555186`. The instruction is 4 bytes long (`4c 8d 60 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 426, line 73: `jmp .Add_Node_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x555555555186 <Add_Node.Add_Node_Look+22>:    jmp    0x555555555170 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559038     93824992251960         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** This jump asks nothing. It always goes to `.Add_Node_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 426, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x555555559038
0x555555559038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559038     93824992251960         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559038
0x555555559038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559038`. That is the address: `0x555555559038`. That is the place that we call `Text+4096`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x555555559030`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x555555559030` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559038` (`Text+4096`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 148 of 426, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x555555555174 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559038     93824992251960         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 426, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Node.Add_Node_Look+8>:    je     0x555555555188 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559038     93824992251960         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555188     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555178` and is now `0x555555555188`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 426, line 75: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555188 <Add_Node.Add_Node_Make>:    mov    edi,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555559038     93824992251960         es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x18               24                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518d     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000004    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It puts the number 24 (in hex `0x18`) into `edi`. That fills 4 bytes. Before, `edi` held 40 (in hex `0x28`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x28` and is now `0x18`. `rip` was `0x555555555188` and is now `0x55555555518d`. The instruction is 5 bytes long (`bf 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `hash.asm`: the source code

```nasm
;
; FILE: hash.asm
;
; DESCRIPTION:
; Turns words into places of a table.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Word_0:
  db        "key", 0                                            ; word 0
Word_1:
  db        "lamp", 0                                           ; word 1
Word_2:
  db        "door", 0                                           ; word 2
Word_3:
  db        "card", 0                                           ; word 3
Words:
  dq        Word_0, Word_1, Word_2, Word_3                      ; addresses of all words
Text:
  db        "%-5s %08X  place %d", 10, 0                        ; line for one word

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes a number out of a text.
;
; @details Each letter changes the whole number.
;
; @param   rdi  address of the text
; @retval  eax  the number
;
Hash:
.Hash_Start:
  mov       eax, 5381                                           ; begin with any number
.Hash_Next:
  movzx     r10d, byte [rdi]                                    ; load one letter
  cmp       r10d, 0                                             ; is this the end?
  je        .Hash_Done                                          ; yes, stop
  imul      eax, eax, 33                                        ; mix the bits
  add       eax, r10d                                           ; add the letter
  inc       rdi                                                 ; go to the next one
  jmp       .Hash_Next                                          ; repeat
.Hash_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the number and the place of four words.
;
; @details The table has 8 places. So the lowest 3 bits are enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with word 0
.main_Next:
  lea       rax, [Words]                                        ; load address of the list
  mov       r12, [rax+rbx*8]                                    ; load address of one word
  mov       rdi, r12                                            ; load it as the parameter
  call      Hash                                                ; make a number
  mov       rsi, r12                                            ; load address of the word
  mov       edx, eax                                            ; load the number
  mov       ecx, eax                                            ; load it again
  and       ecx, 7                                              ; keep the lowest 3 bits
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next word
  cmp       ebx, 4                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Word_0:`                                                 | A name for the memory that follows. In the code, `Word_0` is the address of its first byte, and `[Word_0]` is what lies there. |
| 24       | `db "key", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 25       | `Word_1:`                                                 | A name for the memory that follows. In the code, `Word_1` is the address of its first byte, and `[Word_1]` is what lies there. |
| 26       | `db "lamp", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 27       | `Word_2:`                                                 | A name for the memory that follows. In the code, `Word_2` is the address of its first byte, and `[Word_2]` is what lies there. |
| 28       | `db "door", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 29       | `Word_3:`                                                 | A name for the memory that follows. In the code, `Word_3` is the address of its first byte, and `[Word_3]` is what lies there. |
| 30       | `db "card", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Words:`                                                  | A name for the memory that follows. In the code, `Words` is the address of its first byte, and `[Words]` is what lies there. |
| 32       | `dq Word_0, Word_1, Word_2, Word_3`                       | It writes 4 numbers into memory. `dq` means 8 bytes for each number. |
| 33       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 34       | `db "%-5s %08X place %d", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 40       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 50       | `Hash:`                                                   | The function `Hash` begins here. What it does: Makes a number out of a text. |
| 51       | `.Hash_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hash_Start`. |
| 52       | `mov eax, 5381`                                           | It puts the number 5381 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 53       | `.Hash_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hash_Next`. |
| 54       | `movzx r10d, byte [rdi]`                                  | It copies the number in memory at the address in `rdi` (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 55       | `cmp r10d, 0`                                             | It compares the number in `r10d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 56       | `je .Hash_Done`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Hash_Done`. If no, it simply goes on with the next line. |
| 57       | `imul eax, eax, 33`                                       | It multiplies the number in `eax` by 33 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 58       | `add eax, r10d`                                           | It adds the number in `r10d` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 59       | `inc rdi`                                                 | It adds 1 to `rdi` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 60       | `jmp .Hash_Next`                                          | It jumps to `.Hash_Next`, always, without a question. The program goes on there. No flag changes. |
| 61       | `.Hash_Done:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hash_Done`. |
| 62       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 72       | `main:`                                                   | The function `main` begins here. What it does: Shows the number and the place of four words. |
| 73       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 74       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 75       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 76       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 77       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 78       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 79       | `lea rax, [Words]`                                        | It works out the address of `Words` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `mov r12, [rax+rbx*8]`                                    | It goes to the memory at the address in `rax` plus `rbx` times 8, reads 8 bytes and copies them into `r12`. The memory keeps its number. The old number in `r12` is gone. No flag changes. |
| 81       | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 82       | `call Hash`                                               | It calls the function `Hash`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Hash`. When `Hash` is done, its `ret` comes back to the next line. What `Hash` does: Makes a number out of a text. |
| 83       | `mov rsi, r12`                                            | It copies the number in `r12` into `rsi`. `r12` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 84       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 85       | `mov ecx, eax`                                            | It copies the number in `eax` into `ecx`. `eax` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 86       | `and ecx, 7`                                              | It keeps the bits of `ecx` where the number 7 also has a 1, and sets all others to 0. Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 87       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 89       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 90       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 91       | `cmp ebx, 4`                                              | It compares the number in `ebx` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 92       | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 93       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 94       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 95       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 96       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 97       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 98       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 104      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `hash` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK056
$ nasm -f elf64 hash.asm
$ gcc hash.o -o hash
$ gdb -q ./hash
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555515b in main ()
(gdb) x/i $rip
=> 0x55555555515b <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 56 hash
```

#### Step 1 of 190, line 74: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555515b <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515c     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555515b` and is now `0x55555555515c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 190, line 75: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555515c <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515e     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555515c` and is now `0x55555555515e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 190, line 76: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555515e <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555162     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555515e` and is now `0x555555555162`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 190, line 77: `xor ebx, ebx`

*begin with word 0*

```text
(gdb) x/i $rip
=> 0x555555555162 <main+7>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555164     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555162` and is now `0x555555555164`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 190, line 79: `lea rax, [Words]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Next>:    lea    rax,[rip+0x2eb8]        # 0x555555558023
(gdb) stepi
(gdb) info registers
* rax 0x555555558023     93824992247843         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558023` goes into `rax`. This is the address of `Words`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558023`. `rip` was `0x555555555164` and is now `0x55555555516b`. The instruction is 7 bytes long (`48 8d 05 b8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 190, line 80: `mov r12, [rax+rbx*8]`

*load address of one word*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+7>:    mov    r12,QWORD PTR [rax+rbx*8]
(gdb) x/8xb 0x555555558023
0x555555558023:    0x10    0x80    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558023     93824992247843         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516f     <main.main_Next+11>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
(gdb) x/8xb 0x555555558023
0x555555558023:    0x10    0x80    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558023` and `rbx` holds `0`. It calculates `rax+rbx*8` and gets `0x555555558023`. That is the place that we call `Words`. It copies 8 bytes from the memory at `[rax+rbx*8]` into `r12`. The number is `0x555555558010`. Before, `r12` held `0x7fffffffeaf8`. That old number is gone now. The memory at `[rax+rbx*8]` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`4c 8b 24 d8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558023` (`Words`): `10 80 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555558010`.

#### Step 7 of 190, line 81: `mov rdi, r12`

*load it as the parameter*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+11>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x555555558023     93824992247843         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Next+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x555555558010`. Before, `rdi` held `1`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555516f` and is now `0x555555555172`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 190, line 82: `call Hash`

*make a number*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+14>:    call   0x555555555140 <Hash.Hash_Start>
(gdb) stepi
(gdb) info registers
  rax 0x555555558023     93824992247843         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Hash.Hash_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555177`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Hash`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555172` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `77 51 55 55 55 55 00 00`. As a number that is `0x555555555177`.

#### Step 9 of 190, line 52: `mov eax, 5381`

*begin with any number*

```text
(gdb) x/i $rip
=> 0x555555555140 <Hash.Hash_Start>:    mov    eax,0x1505
(gdb) stepi
(gdb) info registers
* rax 0x1505             5381                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Hash.Hash_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It puts the number 5381 (in hex `0x1505`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558023`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558023` and is now `0x1505`. `rip` was `0x555555555140` and is now `0x555555555145`. The instruction is 5 bytes long (`b8 05 15 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 190, line 54: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555145 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x6b
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x6b               107                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Hash.Hash_Next+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/1xb 0x555555558010
0x555555558010:    0x6b
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Word_0`. It takes the small number 107 (in hex `0x6b`) from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 107 (in hex `0x6b`).
- **Registers:**  `r10` was `0x0` and is now `0x6b`. `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Word_0`): `6b`. The lowest byte stands first. Reading does not change them.

#### Step 11 of 190, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555149 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x6b               107                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514d     <Hash.Hash_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `cmp` compares `r10d`, which holds 107 (in hex `0x6b`), with the number `0`. Secretly it subtracts: 107 − 0 = 107. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 190, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514d <Hash.Hash_Next+8>:    je     0x55555555515a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x6b               107                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Hash.Hash_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x55555555514f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 190, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x55555555514f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0x2b5a5            177573                 r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x6b               107                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Hash.Hash_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It multiplies with a sign: 5381 × 33 = 177573. The result goes into `eax`.
- **Registers:**  `rax` was `0x1505` and is now `0x2b5a5`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 190, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x555555555152 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x2b610            177680                 r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x6b               107                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Hash.Hash_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `eax` held 177573 (in hex `0x2b5a5`). `r10d` holds 107 (in hex `0x6b`). The processor calculates 177573 + 107 = 177680 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2b5a5` and is now `0x2b610`. `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 190, line 59: `inc rdi`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555155 <Hash.Hash_Next+16>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x6b               107                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Hash.Hash_Next+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `rdi` held `0x555555558010`. `inc` adds 1, and now it holds `0x555555558011`.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x555555558011`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 190, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555158 <Hash.Hash_Next+19>:    jmp    0x555555555145 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x6b               107                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Hash.Hash_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555158` and is now `0x555555555145`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 190, line 54: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555145 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x65
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x65               101                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Hash.Hash_Next+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/1xb 0x555555558011
0x555555558011:    0x65
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558011`. That is the address: `0x555555558011`. That is the place that we call `Word_0+1`. It takes the small number 101 (in hex `0x65`) from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 101 (in hex `0x65`).
- **Registers:**  `r10` was `0x6b` and is now `0x65`. `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Word_0+1`): `65`. The lowest byte stands first. Reading does not change them.

#### Step 18 of 190, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555149 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x65               101                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514d     <Hash.Hash_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `cmp` compares `r10d`, which holds 101 (in hex `0x65`), with the number `0`. Secretly it subtracts: 101 − 0 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 190, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514d <Hash.Hash_Next+8>:    je     0x55555555515a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x65               101                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Hash.Hash_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x55555555514f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 190, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x55555555514f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0x597810           5863440                r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x65               101                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Hash.Hash_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It multiplies with a sign: 177680 × 33 = 5863440. The result goes into `eax`.
- **Registers:**  `rax` was `0x2b610` and is now `0x597810`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 190, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x555555555152 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x597875           5863541                r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x65               101                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Hash.Hash_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `eax` held 5863440 (in hex `0x597810`). `r10d` holds 101 (in hex `0x65`). The processor calculates 5863440 + 101 = 5863541 and puts the result into `eax`.
- **Registers:**  `rax` was `0x597810` and is now `0x597875`. `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 190, line 59: `inc rdi`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555155 <Hash.Hash_Next+16>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x65               101                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Hash.Hash_Next+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `rdi` held `0x555555558011`. `inc` adds 1, and now it holds `0x555555558012`.
- **Registers:**  `rdi` was `0x555555558011` and is now `0x555555558012`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 190, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555158 <Hash.Hash_Next+19>:    jmp    0x555555555145 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x65               101                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Hash.Hash_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555158` and is now `0x555555555145`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 190, line 54: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555145 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x79
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x79               121                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Hash.Hash_Next+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/1xb 0x555555558012
0x555555558012:    0x79
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Word_0+2`. It takes the small number 121 (in hex `0x79`) from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 121 (in hex `0x79`).
- **Registers:**  `r10` was `0x65` and is now `0x79`. `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Word_0+2`): `79`. The lowest byte stands first. Reading does not change them.

#### Step 25 of 190, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555149 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x79               121                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514d     <Hash.Hash_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `cmp` compares `r10d`, which holds 121 (in hex `0x79`), with the number `0`. Secretly it subtracts: 121 − 0 = 121. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 190, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514d <Hash.Hash_Next+8>:    je     0x55555555515a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x79               121                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Hash.Hash_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x55555555514f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 190, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x55555555514f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0xb888715          193496853              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x79               121                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Hash.Hash_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It multiplies with a sign: 5863541 × 33 = 193496853. The result goes into `eax`.
- **Registers:**  `rax` was `0x597875` and is now `0xb888715`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 190, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x555555555152 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x79               121                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Hash.Hash_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `eax` held 193496853 (in hex `0xb888715`). `r10d` holds 121 (in hex `0x79`). The processor calculates 193496853 + 121 = 193496974 and puts the result into `eax`.
- **Registers:**  `rax` was `0xb888715` and is now `0xb88878e`. `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 190, line 59: `inc rdi`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555155 <Hash.Hash_Next+16>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x79               121                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Hash.Hash_Next+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `rdi` held `0x555555558012`. `inc` adds 1, and now it holds `0x555555558013`.
- **Registers:**  `rdi` was `0x555555558012` and is now `0x555555558013`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 190, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555158 <Hash.Hash_Next+19>:    jmp    0x555555555145 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x79               121                    ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Hash.Hash_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555158` and is now `0x555555555145`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 190, line 54: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555145 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Hash.Hash_Next+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/1xb 0x555555558013
0x555555558013:    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558013`. That is the address: `0x555555558013`. That is the place that we call `Word_0+3`. It takes the small number `0` from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x79` and is now `0x0`. `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Word_0+3`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 32 of 190, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555149 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514d     <Hash.Hash_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `cmp` compares `r10d`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 190, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514d <Hash.Hash_Next+8>:    je     0x55555555515a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Hash.Hash_Done>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Hash_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x55555555515a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 190, line 62: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515a <Hash.Hash_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Next+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555177`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555515a` and is now `0x555555555177`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `77 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 35 of 190, line 83: `mov rsi, r12`

*load address of the word*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+19>:    mov    rsi,r12
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517a     <main.main_Next+22>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It copies 8 bytes from `r12` into `rsi`. The number is `0x555555558010`. Before, `rsi` held `0x7fffffffeaf8`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`4c 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 190, line 84: `mov edx, eax`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Next+22>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0xb88878e          193496974              r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517c     <main.main_Next+24>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 193496974 (in hex `0xb88878e`). Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0xb88878e`. `rip` was `0x55555555517a` and is now `0x55555555517c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 190, line 85: `mov ecx, eax`

*load it again*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Next+24>:    mov    ecx,eax
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xb88878e          193496974              r11 0x203              515                    ds     0x0                0
  rdx 0xb88878e          193496974              r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Next+26>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It copies 4 bytes from `eax` into `ecx`. The number is 193496974 (in hex `0xb88878e`). Before, `ecx` held `0x55557dc0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0xb88878e`. `rip` was `0x55555555517c` and is now `0x55555555517e`. The instruction is 2 bytes long (`89 c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 190, line 86: `and ecx, 7`

*keep the lowest 3 bits*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+26>:    and    ecx,0x7
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0xb88878e          193496974              r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Next+29>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 1011 1000 1000 1000 0111 1000 1110 first0000 0000 0000 0000 0000 0000 0000 0111 second0000 0000 0000 0000 0000 0000 0000 0110 result = 6`
- **Registers:**  `rcx` was `0xb88878e` and is now `0x6`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`83 e1 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 190, line 87: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Next+29>:    lea    rdi,[rip+0x2ebb]        # 0x555555558043
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0xb88878e          193496974              r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558043     93824992247875         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Next+36>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558043` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558013` and is now `0x555555558043`. `rip` was `0x555555555181` and is now `0x555555555188`. The instruction is 7 bytes long (`48 8d 3d bb 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 190, line 88: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Next+36>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0xb88878e          193496974              r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558043     93824992247875         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <main.main_Next+38>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 193496974 (in hex `0xb88878e`).
- **Registers:**  `rax` was `0xb88878e` and is now `0x0`. `rip` was `0x555555555188` and is now `0x55555555518a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 190, line 89: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Next+38>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518f     <main.main_Next+43>   gs_base 0x0                0
* r8  0x18               24                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x6` and is now `0x0`. `rdx` was `0xb88878e` and is now `0x0`. `rsi` was `0x555555558010` and is now `0x7fffffffe800`. `rdi` was `0x555555558043` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x18`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555518a` and is now `0x55555555518f`. The instruction is 5 bytes long (`e8 a1 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 190, line 90: `inc ebx`

*go to the next word*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Next+43>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555191     <main.main_Next+45>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x55555555518f` and is now `0x555555555191`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 190, line 91: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555191 <main.main_Next+45>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555194     <main.main_Next+48>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555191` and is now `0x555555555194`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 190, line 92: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Next+48>:    jl     0x555555555164 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555164     <main.main_Next>    gs_base 0x0                0
  r8  0x18               24                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555194` and is now `0x555555555164`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 190, line 79: `lea rax, [Words]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Next>:    lea    rax,[rip+0x2eb8]        # 0x555555558023
(gdb) stepi
(gdb) info registers
* rax 0x555555558023     93824992247843         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558023` goes into `rax`. This is the address of `Words`.
- **Registers:**  `rax` was `0x18` and is now `0x555555558023`. `rip` was `0x555555555164` and is now `0x55555555516b`. The instruction is 7 bytes long (`48 8d 05 b8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 190, line 80: `mov r12, [rax+rbx*8]`

*load address of one word*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+7>:    mov    r12,QWORD PTR [rax+rbx*8]
(gdb) x/8xb 0x55555555802b
0x55555555802b:    0x14    0x80    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558023     93824992247843         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516f     <main.main_Next+11>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
(gdb) x/8xb 0x55555555802b
0x55555555802b:    0x14    0x80    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558023` and `rbx` holds `1`. It calculates `rax+rbx*8` and gets `0x55555555802b`. That is the place that we call `Words+8`. It copies 8 bytes from the memory at `[rax+rbx*8]` into `r12`. The number is `0x555555558014`. Before, `r12` held `0x555555558010`. That old number is gone now. The memory at `[rax+rbx*8]` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x555555558010` and is now `0x555555558014`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`4c 8b 24 d8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555802b` (`Words+8`): `14 80 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555558014`.

#### Step 47 of 190, line 81: `mov rdi, r12`

*load it as the parameter*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+11>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x555555558023     93824992247843         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Next+14>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x555555558014`. Before, `rdi` held `0x7fffffffe7d0`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558014`. `rip` was `0x55555555516f` and is now `0x555555555172`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 190, line 82: `call Hash`

*make a number*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+14>:    call   0x555555555140 <Hash.Hash_Start>
(gdb) stepi
(gdb) info registers
  rax 0x555555558023     93824992247843         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Hash.Hash_Start>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555177`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Hash`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555172` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `77 51 55 55 55 55 00 00`. As a number that is `0x555555555177`.

#### Step 49 of 190, line 52: `mov eax, 5381`

*begin with any number*

```text
(gdb) x/i $rip
=> 0x555555555140 <Hash.Hash_Start>:    mov    eax,0x1505
(gdb) stepi
(gdb) info registers
* rax 0x1505             5381                   r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Hash.Hash_Next>    gs_base 0x0                0
  r8  0x18               24                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It puts the number 5381 (in hex `0x1505`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558023`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558023` and is now `0x1505`. `rip` was `0x555555555140` and is now `0x555555555145`. The instruction is 5 bytes long (`b8 05 15 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 190, line 54: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555145 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x6c
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x6c               108                    ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Hash.Hash_Next+4>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/1xb 0x555555558014
0x555555558014:    0x6c
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558014`. That is the address: `0x555555558014`. That is the place that we call `Word_1`. It takes the small number 108 (in hex `0x6c`) from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 108 (in hex `0x6c`).
- **Registers:**  `r10` was `0x1010` and is now `0x6c`. `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Word_1`): `6c`. The lowest byte stands first. Reading does not change them.

#### Step 51 of 190, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555149 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x6c               108                    ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514d     <Hash.Hash_Next+8>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** `cmp` compares `r10d`, which holds 108 (in hex `0x6c`), with the number `0`. Secretly it subtracts: 108 − 0 = 108. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 190, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514d <Hash.Hash_Next+8>:    je     0x55555555515a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x6c               108                    ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Hash.Hash_Next+10>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555177    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x55555555514f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 11 to 150 of the 426 steps of `tree`.** You find all of them in the extra book [41-links.pdf](../textbook/steps/41-links.pdf).

**This page shows the steps 1 to 52 of the 190 steps of `hash`.** You find all of them in the extra book [41-links.pdf](../textbook/steps/41-links.pdf).

---

## More Programs

The extra book [41-links.pdf](../textbook/steps/41-links.pdf) shows the steps of the other programs of this chapter, too: `broken` (22), `fixed` (27), `height` (542), `order` (22), `snake` (460), `turn` (134).

[Back to Week 56](WEEK056.md)
