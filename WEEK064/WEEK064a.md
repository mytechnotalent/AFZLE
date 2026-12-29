# Week 64a: Every Line and Every Step in GDB

This is the second notebook of [Week 64](WEEK064.md), *Threads: Locks, Deadlocks and Loading While the Game Goes On*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 63a](../WEEK063/WEEK063a.md) has stopped. There you also find the source code of `door`, and the way into `gdb`.

#### Step 6 of 84, line 152: `call Start_Thread`

*start the first one*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main+19>:    call   0x5555555551b5 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x5555555551b5     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551fa    0x0000000000000000
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551fa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x5555555551f5` and is now `0x5555555551b5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `fa 51 55 55 55 55 00 00`. As a number that is `0x5555555551fa`.

#### Step 7 of 84, line 109: `sub rsp, 24`

*room for the name of the thread*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551b9     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x00005555555551fa
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe828`. The processor calculates 0x7fffffffe828 − 24 = 0x7fffffffe810 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe810`. `rip` was `0x5555555551b5` and is now `0x5555555551b9`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 84, line 110: `mov rdx, rdi`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    rdx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
* rdx 0x555555555180     93824992235904         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551bc     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x00005555555551fa
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rdx`. The number is `0x555555555180`. Before, `rdx` held `0x7fffffffe988`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x7fffffffe988` and is now `0x555555555180`. `rip` was `0x5555555551b9` and is now `0x5555555551bc`. The instruction is 3 bytes long (`48 89 fa`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 84, line 111: `mov rcx, rsi`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551bc <Start_Thread.Start_Thread_Push_Registers+7>:    mov    rcx,rsi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555180     93824992235904         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551bf     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x00005555555551fa
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsi` into `rcx`. The number is `0`. Before, `rcx` held `0x555555557db0`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x555555557db0` and is now `0x0`. `rip` was `0x5555555551bc` and is now `0x5555555551bf`. The instruction is 3 bytes long (`48 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 84, line 112: `mov rdi, rsp`

*place 1: room for the name*

```text
(gdb) x/i $rip
=> 0x5555555551bf <Start_Thread.Start_Thread_Push_Registers+10>:    mov    rdi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555180     93824992235904         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe810     140737488349200        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551c2     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x00005555555551fa
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdi`. The number is `0x7fffffffe810`. Before, `rdi` held `0x555555555180`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555555180` and is now `0x7fffffffe810`. `rip` was `0x5555555551bf` and is now `0x5555555551c2`. The instruction is 3 bytes long (`48 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 84, line 113: `xor esi, esi`

*place 2: nothing special*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <Start_Thread.Start_Thread_Push_Registers+13>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555180     93824992235904         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe810     140737488349200        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551c4     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x00005555555551fa
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551c2` and is now `0x5555555551c4`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 84, line 114: `call pthread_create wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <Start_Thread.Start_Thread_Push_Registers+15>:    call   0x555555555040 <pthread_create@plt>
(gdb) nexti
[New Thread 0x7ffff7bff6c0 (LWP 89170)]
(gdb) info registers
* rax 0x0                0                    * r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x0                0                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ca4768     140737350616936      * r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551c9     <Start_Thread.Start…   gs_base 0x0                0
* r8  0x7ffff7bff6c0     140737349940928      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x00005555555551fa
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x1c    0x63    0x0c    0x00    0x24    0xdf    0x02    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_create wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rcx` was `0x0` and is now `0x7ffff7ca4768`. `rdx` was `0x555555555180` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe728`. `rdi` was `0x7fffffffe810` and is now `0x7fffffffe730`. `r8` was `0x7ffff7e12680` and is now `0x7ffff7bff6c0`. `r9` was `0x7ffff7e13fa0` and is now `0x7fffffffe727`. `r10` was `0x0` and is now `0x8`. `r11` was `0x203` and is now `0x246`. `rip` was `0x5555555551c4` and is now `0x5555555551c9`. The instruction is 5 bytes long (`e8 77 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 84, line 115: `mov rax, [rsp]`

*load the name*

```text
(gdb) x/i $rip
=> 0x5555555551c9 <Start_Thread.Start_Thread_Push_Registers+20>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x7fffffffe810
0x7fffffffe810:    0xc0    0xf6    0xbf    0xf7    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551cd     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x00005555555551fa
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe810
0x7fffffffe810:    0xc0    0xf6    0xbf    0xf7    0xff    0x7f    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x53    0x2e    0x0b    0x00    0xed    0x13    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe810`. That is the address: `0x7fffffffe810`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ffff7bff6c0`. Before, `rax` held `0`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ffff7bff6c0`. `rip` was `0x5555555551c9` and is now `0x5555555551cd`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe810`: `c0 f6 bf f7 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ffff7bff6c0`.

#### Step 14 of 84, line 117: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551cd <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x5555555551d1     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551fa    0x0000000000000000
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x53    0x2e    0x0b    0x00    0xed    0x13    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe810`. The processor calculates 0x7fffffffe810 + 24 = 0x7fffffffe828 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe810` and is now `0x7fffffffe828`. `rip` was `0x5555555551cd` and is now `0x5555555551d1`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 84, line 118: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551fa     <main+24>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x53    0x2e    0x0b    0x00    0xed    0x13    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551fa`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `rip` was `0x5555555551d1` and is now `0x5555555551fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `fa 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 84, line 153: `mov rbx, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x5555555551fa <main+24>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
* rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551fd     <main+27>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x7e    0x4d    0x0a    0x00    0xc2    0xf4    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ffff7bff6c0`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7ffff7bff6c0`. `rip` was `0x5555555551fa` and is now `0x5555555551fd`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 84, line 154: `lea rdi, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x5555555551fd <main+27>:    lea    rdi,[rip+0xffffffffffffff7c]        # 0x555555555180 <Work.Work_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
* rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555204     <main+34>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x7e    0x4d    0x0a    0x00    0xc2    0xf4    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555180` goes into `rdi`.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0x555555555180`. `rip` was `0x5555555551fd` and is now `0x555555555204`. The instruction is 7 bytes long (`48 8d 3d 7c ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 84, line 155: `mov esi, 1`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x555555555204 <main+34>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555209     <main+39>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x7e    0x4d    0x0a    0x00    0xc2    0xf4    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe728` (with a sign that is -6360). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe728` and is now `0x1`. `rip` was `0x555555555204` and is now `0x555555555209`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 84, line 156: `call Start_Thread`

*start the second one*

```text
(gdb) x/i $rip
=> 0x555555555209 <main+39>:    call   0x5555555551b5 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x5555555551b5     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x000055555555520e    0x0000000000000000
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x7e    0x4d    0x0a    0x00    0xc2    0xf4    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555520e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x555555555209` and is now `0x5555555551b5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `0e 52 55 55 55 55 00 00`. As a number that is `0x55555555520e`.

#### Step 20 of 84, line 109: `sub rsp, 24`

*room for the name of the thread*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551b9     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x000055555555520e
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x7e    0x4d    0x0a    0x00    0xc2    0xf4    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe828`. The processor calculates 0x7fffffffe828 − 24 = 0x7fffffffe810 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe810`. `rip` was `0x5555555551b5` and is now `0x5555555551b9`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 84, line 110: `mov rdx, rdi`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    rdx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
* rdx 0x555555555180     93824992235904         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551bc     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x000055555555520e
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x7e    0x4d    0x0a    0x00    0xc2    0xf4    0x04    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rdx`. The number is `0x555555555180`. Before, `rdx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x555555555180`. `rip` was `0x5555555551b9` and is now `0x5555555551bc`. The instruction is 3 bytes long (`48 89 fa`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 84, line 111: `mov rcx, rsi`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551bc <Start_Thread.Start_Thread_Push_Registers+7>:    mov    rcx,rsi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555180     93824992235904         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551bf     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x000055555555520e
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0xf2    0xa0    0x09    0x00    0x4e    0xa1    0x05    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsi` into `rcx`. The number is `1`. Before, `rcx` held `0x7ffff7ca4768`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffff7ca4768` and is now `0x1`. `rip` was `0x5555555551bc` and is now `0x5555555551bf`. The instruction is 3 bytes long (`48 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 84, line 112: `mov rdi, rsp`

*place 1: room for the name*

```text
(gdb) x/i $rip
=> 0x5555555551bf <Start_Thread.Start_Thread_Push_Registers+10>:    mov    rdi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555180     93824992235904         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe810     140737488349200        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551c2     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x000055555555520e
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2b    0xfc    0x06    0x00    0x15    0x46    0x08    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdi`. The number is `0x7fffffffe810`. Before, `rdi` held `0x555555555180`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555555180` and is now `0x7fffffffe810`. `rip` was `0x5555555551bf` and is now `0x5555555551c2`. The instruction is 3 bytes long (`48 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 84, line 113: `xor esi, esi`

*place 2: nothing special*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <Start_Thread.Start_Thread_Push_Registers+13>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555180     93824992235904         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe810     140737488349200        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551c4     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x000055555555520e
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0x10    0x69    0x06    0x00    0x30    0xd9    0x08    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `1`.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x5555555551c2` and is now `0x5555555551c4`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 84, line 114: `call pthread_create wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <Start_Thread.Start_Thread_Push_Registers+15>:    call   0x555555555040 <pthread_create@plt>
(gdb) nexti
[New Thread 0x7ffff73fe6c0 (LWP 89171)]
(gdb) info registers
* rax 0x0                0                      r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551c9     <Start_Thread.Start…   gs_base 0x0                0
* r8  0x7ffff73fe6c0     140737341548224      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff73fe6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x000055555555520e
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/31xb 0x555555558010
0x555555558010:    0xa0    0xda    0x05    0x00    0xa0    0x67    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_create wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7bff6c0` and is now `0x0`. `rcx` was `0x1` and is now `0x7ffff7ca4768`. `rdx` was `0x555555555180` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe728`. `rdi` was `0x7fffffffe810` and is now `0x7fffffffe730`. `r8` was `0x7ffff7bff6c0` and is now `0x7ffff73fe6c0`. `rip` was `0x5555555551c4` and is now `0x5555555551c9`. The instruction is 5 bytes long (`e8 77 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 84, line 115: `mov rax, [rsp]`

*load the name*

```text
(gdb) x/i $rip
=> 0x5555555551c9 <Start_Thread.Start_Thread_Push_Registers+20>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x7fffffffe810
0x7fffffffe810:    0xc0    0xe6    0x3f    0xf7    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x5555555551cd     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x00007ffff73fe6c0    0x0000000000000000
0x7fffffffe820:    0x0000000000000000    0x000055555555520e
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe810
0x7fffffffe810:    0xc0    0xe6    0x3f    0xf7    0xff    0x7f    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0xa0    0xda    0x05    0x00    0xa0    0x67    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe810`. That is the address: `0x7fffffffe810`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ffff73fe6c0`. Before, `rax` held `0`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ffff73fe6c0`. `rip` was `0x5555555551c9` and is now `0x5555555551cd`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe810`: `c0 e6 3f f7 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ffff73fe6c0`.

#### Step 27 of 84, line 117: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551cd <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x5555555551d1     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x000055555555520e    0x0000000000000000
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x5f    0xe2    0x01    0x00    0xe1    0x5f    0x0d    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe810`. The processor calculates 0x7fffffffe810 + 24 = 0x7fffffffe828 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe810` and is now `0x7fffffffe828`. `rip` was `0x5555555551cd` and is now `0x5555555551d1`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 84, line 118: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555520e     <main+44>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0xc6    0x4b    0x01    0x00    0x7a    0xf6    0x0d    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555520e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `rip` was `0x5555555551d1` and is now `0x55555555520e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `0e 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 84, line 157: `mov r12, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x55555555520e <main+44>:    mov    r12,rax
(gdb) stepi
[Thread 0x7ffff7bff6c0 (LWP 89170) exited]
[Thread 0x7ffff73fe6c0 (LWP 89171) exited]
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                    * r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555211     <main+47>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x7ffff73fe6c0`. Before, `r12` held `0x7fffffffe978`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffe978` and is now `0x7ffff73fe6c0`. `rip` was `0x55555555520e` and is now `0x555555555211`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 84, line 158: `mov rdi, rbx`

*load the first name*

```text
(gdb) x/i $rip
=> 0x555555555211 <main+47>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555214     <main+50>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x7ffff7bff6c0`. Before, `rdi` held `0x7fffffffe730`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0x7ffff7bff6c0`. `rip` was `0x555555555211` and is now `0x555555555214`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 84, line 159: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x555555555214 <main+50>:    call   0x5555555551d2 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x5555555551d2     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x0000555555555219    0x0000000000000000
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555219`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x555555555214` and is now `0x5555555551d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `19 52 55 55 55 55 00 00`. As a number that is `0x555555555219`.

#### Step 32 of 84, line 130: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d2 <Wait_For.Wait_For_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe728     140737488348968        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x5555555551d6     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x0000555555555219
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe828`. The processor calculates 0x7fffffffe828 − 8 = 0x7fffffffe820 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe820`. `rip` was `0x5555555551d2` and is now `0x5555555551d6`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 33 of 84, line 131: `xor esi, esi`

*we don't need its answer*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <Wait_For.Wait_For_Push_Registers+4>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe727     140737488348967        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x5555555551d8     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x0000555555555219
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0xffffe728` (with a sign that is -6360).
- **Registers:**  `rsi` was `0x7fffffffe728` and is now `0x0`. `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 84, line 132: `call pthread_join wrt ..plt`

*wait*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <Wait_For.Wait_For_Push_Registers+6>:    call   0x555555555050 <pthread_join@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551dd
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x5555555551dd     <Wait_For.Wait_For_…   gs_base 0x0                0
* r8  0x7ffff7bff980     140737349941632      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x0000555555555219
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_join wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff73fe6c0` and is now `0x0`. `rcx` was `0x7ffff7ca4768` and is now `0x7ffff7ffd000`. `rdx` was `0x0` and is now `0x7ffff7bff6c0`. `rsi` was `0x0` and is now `0x7ffff7ffd820`. `rdi` was `0x7ffff7bff6c0` and is now `0x2800000`. `r8` was `0x7ffff73fe6c0` and is now `0x7ffff7bff980`. `r9` was `0x7fffffffe727` and is now `0x7ffff7ffcac0`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`e8 73 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 84, line 134: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551dd <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x5555555551e1     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x0000555555555219    0x0000000000000000
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe820`. The processor calculates 0x7fffffffe820 + 8 = 0x7fffffffe828 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe820` and is now `0x7fffffffe828`. `rip` was `0x5555555551dd` and is now `0x5555555551e1`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 84, line 135: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <Wait_For.Wait_For_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555219     <main+55>           gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555219`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `rip` was `0x5555555551e1` and is now `0x555555555219`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `19 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 37 of 84, line 160: `mov rdi, r12`

*load the second name*

```text
(gdb) x/i $rip
=> 0x555555555219 <main+55>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555521c     <main+58>           gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x7ffff73fe6c0`. Before, `rdi` held `0x2800000`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x2800000` and is now `0x7ffff73fe6c0`. `rip` was `0x555555555219` and is now `0x55555555521c`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 84, line 161: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x55555555521c <main+58>:    call   0x5555555551d2 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x5555555551d2     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x0000555555555221    0x0000000000000000
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555221`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x55555555521c` and is now `0x5555555551d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `21 52 55 55 55 55 00 00`. As a number that is `0x555555555221`.

#### Step 39 of 84, line 130: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d2 <Wait_For.Wait_For_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x5555555551d6     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x0000555555555221
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe828`. The processor calculates 0x7fffffffe828 − 8 = 0x7fffffffe820 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe820`. `rip` was `0x5555555551d2` and is now `0x5555555551d6`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 84, line 131: `xor esi, esi`

*we don't need its answer*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <Wait_For.Wait_For_Push_Registers+4>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x5555555551d8     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x0000555555555221
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0xf7ffd820` (with a sign that is -134227936).
- **Registers:**  `rsi` was `0x7ffff7ffd820` and is now `0x0`. `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 84, line 132: `call pthread_join wrt ..plt`

*wait*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <Wait_For.Wait_For_Push_Registers+6>:    call   0x555555555050 <pthread_join@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x5555555551dd
(gdb) continue
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x5555555551dd     <Wait_For.Wait_For_…   gs_base 0x0                0
* r8  0x7ffff73fe980     140737341548928      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x0000555555555221
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_join wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x7ffff7bff6c0` and is now `0x7ffff73fe6c0`. `rsi` was `0x0` and is now `0x7ffff7ffd820`. `rdi` was `0x7ffff73fe6c0` and is now `0x2800000`. `r8` was `0x7ffff7bff980` and is now `0x7ffff73fe980`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`e8 73 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 84, line 134: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551dd <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x5555555551e1     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x0000555555555221    0x0000000000000000
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe820`. The processor calculates 0x7fffffffe820 + 8 = 0x7fffffffe828 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe820` and is now `0x7fffffffe828`. `rip` was `0x5555555551dd` and is now `0x5555555551e1`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 84, line 135: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <Wait_For.Wait_For_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555221     <main+63>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555221`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `rip` was `0x5555555551e1` and is now `0x555555555221`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `21 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 84, line 162: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555221 <main+63>:    lea    rdi,[rip+0x2df4]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555228     <main+70>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x2800000` and is now `0x55555555801c`. `rip` was `0x555555555221` and is now `0x555555555228`. The instruction is 7 bytes long (`48 8d 3d f4 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 84, line 163: `mov esi, [Coins]`

*load the left bag*

```text
(gdb) x/i $rip
=> 0x555555555228 <main+70>:    mov    esi,DWORD PTR [rip+0x2de2]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555522e     <main+76>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Coins`. It copies 4 bytes from the memory at `[Coins]` into `esi`. The number is `0`. Before, `esi` held `0xf7ffd820`. That old number is gone now. The memory at `[Coins]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7ffff7ffd820` and is now `0x0`. `rip` was `0x555555555228` and is now `0x55555555522e`. The instruction is 6 bytes long (`8b 35 e2 2d 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Coins`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 46 of 84, line 164: `mov edx, [Coins+4]`

*load the right bag*

```text
(gdb) x/i $rip
=> 0x55555555522e <main+76>:    mov    edx,DWORD PTR [rip+0x2de0]        # 0x555555558014
(gdb) x/4xb 0x555555558014
0x555555558014:    0x40    0x42    0x0f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0xf4240            1000000                r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555234     <main+82>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/4xb 0x555555558014
0x555555558014:    0x40    0x42    0x0f    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558014`. That is the place that we call `Coins+4`. It copies 4 bytes from the memory at `[Coins+4]` into `edx`. The number is 1000000 (in hex `0xf4240`). Before, `edx` held `0xf73fe6c0`. That old number is gone now. The memory at `[Coins+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff73fe6c0` and is now `0xf4240`. `rip` was `0x55555555522e` and is now `0x555555555234`. The instruction is 6 bytes long (`8b 15 e0 2d 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Coins+4`): `40 42 0f 00`. The lowest byte stands first. Reading does not change them. As a number that is 1000000 (in hex `0xf4240`).

#### Step 47 of 84, line 165: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555234 <main+82>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0xf4240            1000000                r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555236     <main+84>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555234` and is now `0x555555555236`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 84, line 166: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555236 <main+84>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x55555555523b
(gdb) continue
(gdb) info registers
* rax 0x16               22                   * r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7fffffffe680     140737488348800        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe630     140737488348720        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555523b     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x16               22                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rcx` was `0x7ffff7ffd000` and is now `0x0`. `rdx` was `0xf4240` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe680`. `rdi` was `0x55555555801c` and is now `0x7fffffffe630`. `r8` was `0x7ffff73fe980` and is now `0x16`. `r9` was `0x7ffff7ffcac0` and is now `0x0`. `r10` was `0x8` and is now `0x1010`. `r11` was `0x246` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555236` and is now `0x55555555523b`. The instruction is 5 bytes long (`e8 f5 fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 84, line 168: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555523b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe680     140737488348800        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe630     140737488348720        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555523d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x16               22                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x55555555523b` and is now `0x55555555523d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 84, line 169: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555523d <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe680     140737488348800        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe630     140737488348720        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x555555555241     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x16               22                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
0x7fffffffe868:    0x00005555555551e2    0x00007fffffffe8b0
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe830`. The processor calculates 0x7fffffffe830 + 8 = 0x7fffffffe838 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe838`. `rip` was `0x55555555523d` and is now `0x555555555241`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 84, line 170: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555241 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe680     140737488348800        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe630     140737488348720        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555243     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
0x7fffffffe870:    0x00007fffffffe8b0    0x00007ffff7fe2d46
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe978`. Then `rsp` becomes 8 larger: `0x7fffffffe838` becomes `0x7fffffffe840`.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe840`. `r12` was `0x7ffff73fe6c0` and is now `0x7fffffffe978`. `rip` was `0x555555555241` and is now `0x555555555243`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe838`. There stood `78 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 84, line 171: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555243 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe680     140737488348800        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe630     140737488348720        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe848     0x7fffffffe848       * rip    0x555555555244     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
0x7fffffffe868:    0x00005555555551e2    0x00007fffffffe8b0
0x7fffffffe878:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe840` becomes `0x7fffffffe848`.
- **Registers:**  `rbx` was `0x7ffff7bff6c0` and is now `0x0`. `rsp` was `0x7fffffffe840` and is now `0x7fffffffe848`. `rip` was `0x555555555243` and is now `0x555555555244`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe840`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 84, line 172: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555244 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe680     140737488348800        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe630     140737488348720        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
0x7fffffffe870:    0x00007fffffffe8b0    0x00007ffff7fe2d46
0x7fffffffe880:    0x0000000000000000    0x049cf307d6fba500
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe848` and is now `0x7fffffffe850`. `rip` was `0x555555555244` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe848`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**Once more from the start.** Some lines run only when somebody else calls them, for example the system. Start the program again, and answer `y` if `gdb` asks. It stops at `main`. Then let it run to such a line:

```bash
(gdb) run
(gdb) tbreak *main-98
(gdb) continue
```

#### Step 54 of 84, line 81: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555180 <Work.Work_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555555180     93824992235904         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
* rsp 0x7ffff7bfee90     0x7ffff7bfee90       * rip    0x555555555184     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee90:    0x00007ffff7bfef70    0x00007ffff7ca3f1a
0x7ffff7bfeea0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7ffff7bfee98`. The processor calculates 0x7ffff7bfee98 − 8 = 0x7ffff7bfee90 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7ffff7bfee98` and is now `0x7ffff7bfee90`. `rip` was `0x555555555180` and is now `0x555555555184`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 55 of 84, line 83: `call Enter_Door`

*wait until nobody is inside*

```text
(gdb) x/i $rip
=> 0x555555555184 <Work.Work_Next>:    call   0x555555555160 <Enter_Door.Enter_Door_Try>
(gdb) stepi
(gdb) info registers
  rax 0x555555555180     93824992235904         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
* rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555160     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0x8e    0xd2    0x0e    0x00    0xb2    0x6f    0x00    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555189`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Enter_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7ffff7bfee90` and is now `0x7ffff7bfee88`. `rip` was `0x555555555184` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7ffff7bfee88`, holds `89 51 55 55 55 55 00 00`. As a number that is `0x555555555189`.

#### Step 56 of 84, line 49: `mov eax, 1`

*1 means closed*

```text
(gdb) x/i $rip
=> 0x555555555160 <Enter_Door.Enter_Door_Try>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555165     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0xd4    0xdc    0x0d    0x00    0x6c    0x65    0x01    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0x55555180`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555555180` and is now `0x1`. `rip` was `0x555555555160` and is now `0x555555555165`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 84, line 50: `xchg eax, [Door]`

*close it, and see how it was*

```text
(gdb) x/i $rip
=> 0x555555555165 <Enter_Door.Enter_Door_Try+5>:    xchg   DWORD PTR [rip+0x2ead],eax        # 0x555555558018
(gdb) x/4xb 0x555555558018
0x555555558018:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x55555555516b     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/4xb 0x555555558018
0x555555558018:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0xd4    0xdc    0x0d    0x00    0x6c    0x65    0x01    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558018`. That is the place that we call `Door`. It swaps two numbers. The memory at `[rip+0x2ead]` held `1` and `eax` held `1`. Now it is the other way around, and no other thread can come in between.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516b`. The instruction is 6 bytes long (`87 05 ad 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558018` (`Door`): `01 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 58 of 84, line 51: `cmp eax, 0`

*was it open?*

```text
(gdb) x/i $rip
=> 0x55555555516b <Enter_Door.Enter_Door_Try+11>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x55555555516e     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0xbf    0x96    0x0c    0x00    0x81    0xab    0x02    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555516b` and is now `0x55555555516e`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 84, line 52: `je .Enter_Door_Done`

*yes, we are inside*

```text
(gdb) x/i $rip
=> 0x55555555516e <Enter_Door.Enter_Door_Try+14>:    je     0x555555555174 <Enter_Door.Enter_Door_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555170     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0xe9    0x68    0x0b    0x00    0x57    0xd9    0x03    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 84, line 53: `pause`

*give the other one some time*

```text
(gdb) x/i $rip
=> 0x555555555170 <Enter_Door.Enter_Door_Try+16>:    pause
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555172     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0xe9    0x68    0x0b    0x00    0x57    0xd9    0x03    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It waits a tiny moment. A thread that waits for another one uses it to be polite to the processor.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`f3 90`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 84, line 54: `jmp .Enter_Door_Try`

*try again*

```text
(gdb) x/i $rip
=> 0x555555555172 <Enter_Door.Enter_Door_Try+18>:    jmp    0x555555555160 <Enter_Door.Enter_Door_Try>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555160     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0xe9    0x68    0x0b    0x00    0x57    0xd9    0x03    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Enter_Door_Try`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555172` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 84, line 49: `mov eax, 1`

*1 means closed*

```text
(gdb) x/i $rip
=> 0x555555555160 <Enter_Door.Enter_Door_Try>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555165     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0xa4    0xd5    0x09    0x00    0x9c    0x6c    0x05    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555165`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 84, line 50: `xchg eax, [Door]`

*close it, and see how it was*

```text
(gdb) x/i $rip
=> 0x555555555165 <Enter_Door.Enter_Door_Try+5>:    xchg   DWORD PTR [rip+0x2ead],eax        # 0x555555558018
(gdb) x/4xb 0x555555558018
0x555555558018:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x55555555516b     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/4xb 0x555555558018
0x555555558018:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x19    0x15    0x08    0x00    0x27    0x2d    0x07    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558018`. That is the place that we call `Door`. It swaps two numbers. The memory at `[rip+0x2ead]` held `1` and `eax` held `1`. Now it is the other way around, and no other thread can come in between.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516b`. The instruction is 6 bytes long (`87 05 ad 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558018` (`Door`): `01 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 64 of 84, line 51: `cmp eax, 0`

*was it open?*

```text
(gdb) x/i $rip
=> 0x55555555516b <Enter_Door.Enter_Door_Try+11>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x55555555516e     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0x19    0x15    0x08    0x00    0x27    0x2d    0x07    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555516b` and is now `0x55555555516e`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 84, line 52: `je .Enter_Door_Done`

*yes, we are inside*

```text
(gdb) x/i $rip
=> 0x55555555516e <Enter_Door.Enter_Door_Try+14>:    je     0x555555555174 <Enter_Door.Enter_Door_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555170     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0xb0    0x91    0x07    0x00    0x90    0xb0    0x07    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 84, line 53: `pause`

*give the other one some time*

```text
(gdb) x/i $rip
=> 0x555555555170 <Enter_Door.Enter_Door_Try+16>:    pause
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555172     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0x48    0x4f    0x06    0x00    0xf8    0xf2    0x08    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It waits a tiny moment. A thread that waits for another one uses it to be polite to the processor.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`f3 90`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 84, line 54: `jmp .Enter_Door_Try`

*try again*

```text
(gdb) x/i $rip
=> 0x555555555172 <Enter_Door.Enter_Door_Try+18>:    jmp    0x555555555160 <Enter_Door.Enter_Door_Try>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555160     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x0000555555555189    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2e    0x06    0x06    0x00    0x12    0x3c    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Enter_Door_Try`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555172` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-110
(gdb) continue
```

#### Step 68 of 84, line 56: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555174 <Enter_Door.Enter_Door_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062f            394799                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
* rsp 0x7ffff73fde90     0x7ffff73fde90       * rip    0x555555555189     <Work.Work_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde90:    0x00007ffff73fdf70    0x00007ffff7ca3f1a
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2e    0x06    0x06    0x00    0x12    0x3c    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555189`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7ffff73fde88` and is now `0x7ffff73fde90`. `rip` was `0x555555555174` and is now `0x555555555189`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7ffff73fde88`. There stood `89 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 69 of 84, line 84: `mov r10d, [Coins]`

*load the left bag*

```text
(gdb) x/i $rip
=> 0x555555555189 <Work.Work_Next+5>:    mov    r10d,DWORD PTR [rip+0x2e80]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x2e    0x06    0x06    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224      * r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde90     0x7ffff73fde90       * rip    0x555555555190     <Work.Work_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde90:    0x00007ffff73fdf70    0x00007ffff7ca3f1a
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/4xb 0x555555558010
0x555555558010:    0x2e    0x06    0x06    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2e    0x06    0x06    0x00    0x12    0x3c    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Coins`. It copies 4 bytes from the memory at `[Coins]` into `r10d`. The number is 394798 (in hex `0x6062e`). Before, `r10d` held `0x6062f`. That old number is gone now. The memory at `[Coins]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x6062f` and is now `0x6062e`. `rip` was `0x555555555189` and is now `0x555555555190`. The instruction is 7 bytes long (`44 8b 15 80 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Coins`): `2e 06 06 00`. The lowest byte stands first. Reading does not change them. As a number that is 394798 (in hex `0x6062e`).

#### Step 70 of 84, line 85: `cmp r10d, 0`

*is it empty?*

```text
(gdb) x/i $rip
=> 0x555555555190 <Work.Work_Next+12>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde90     0x7ffff73fde90       * rip    0x555555555194     <Work.Work_Next+16>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde90:    0x00007ffff73fdf70    0x00007ffff7ca3f1a
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2e    0x06    0x06    0x00    0x12    0x3c    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds 394798 (in hex `0x6062e`), with the number `0`. Secretly it subtracts: 394798 − 0 = 394798. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555190` and is now `0x555555555194`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 84, line 86: `je .Work_Empty`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555194 <Work.Work_Next+16>:    je     0x5555555551a9 <Work.Work_Empty>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde90     0x7ffff73fde90       * rip    0x555555555196     <Work.Work_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde90:    0x00007ffff73fdf70    0x00007ffff7ca3f1a
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2e    0x06    0x06    0x00    0x12    0x3c    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555194` and is now `0x555555555196`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 84, line 87: `dec dword [Coins]`

*take one coin*

```text
(gdb) x/i $rip
=> 0x555555555196 <Work.Work_Next+18>:    dec    DWORD PTR [rip+0x2e74]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x2e    0x06    0x06    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde90     0x7ffff73fde90       * rip    0x55555555519c     <Work.Work_Next+24>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde90:    0x00007ffff73fdf70    0x00007ffff7ca3f1a
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/4xb 0x555555558010
0x555555558010:    0x2d    0x06    0x06    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2d    0x06    0x06    0x00    0x12    0x3c    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Coins`. The memory at `[Coins]` held 394798 (in hex `0x6062e`). `dec` subtracts 1, and now it holds 394797 (in hex `0x6062d`).
- **Registers:**  `rip` was `0x555555555196` and is now `0x55555555519c`. The instruction is 6 bytes long (`ff 0d 74 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Coins`) were `2e 06 06 00` and are now `2d 06 06 00`. The lowest byte stands first. As a number that is 394797 (in hex `0x6062d`).

#### Step 73 of 84, line 88: `inc dword [Coins+4]`

*put it into the right bag*

```text
(gdb) x/i $rip
=> 0x55555555519c <Work.Work_Next+24>:    inc    DWORD PTR [rip+0x2e72]        # 0x555555558014
(gdb) x/4xb 0x555555558014
0x555555558014:    0x12    0x3c    0x09    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde90     0x7ffff73fde90       * rip    0x5555555551a2     <Work.Work_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde90:    0x00007ffff73fdf70    0x00007ffff7ca3f1a
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/4xb 0x555555558014
0x555555558014:    0x13    0x3c    0x09    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2d    0x06    0x06    0x00    0x13    0x3c    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558014`. That is the place that we call `Coins+4`. The memory at `[Coins+4]` held 605202 (in hex `0x93c12`). `inc` adds 1, and now it holds 605203 (in hex `0x93c13`).
- **Registers:**  `rip` was `0x55555555519c` and is now `0x5555555551a2`. The instruction is 6 bytes long (`ff 05 72 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558014` (`Coins+4`) were `12 3c 09 00` and are now `13 3c 09 00`. The lowest byte stands first. As a number that is 605203 (in hex `0x93c13`).

#### Step 74 of 84, line 89: `call Leave_Door`

*let the others in*

```text
(gdb) x/i $rip
=> 0x5555555551a2 <Work.Work_Next+30>:    call   0x555555555175 <Leave_Door.Leave_Door_Open>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
* rsp 0x7ffff73fde88     0x7ffff73fde88       * rip    0x555555555175     <Leave_Door.Leave_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde88:    0x00005555555551a7    0x00007ffff73fdf70
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2d    0x06    0x06    0x00    0x13    0x3c    0x09    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Leave_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7ffff73fde90` and is now `0x7ffff73fde88`. `rip` was `0x5555555551a2` and is now `0x555555555175`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7ffff73fde88`, holds `a7 51 55 55 55 55 00 00`. As a number that is `0x5555555551a7`.

#### Step 75 of 84, line 68: `mov dword [Door], 0`

*0 means open*

```text
(gdb) x/i $rip
=> 0x555555555175 <Leave_Door.Leave_Door_Open>:    mov    DWORD PTR [rip+0x2e99],0x0        # 0x555555558018
(gdb) x/4xb 0x555555558018
0x555555558018:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde88     0x7ffff73fde88       * rip    0x55555555517f     <Leave_Door.Leave_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde88:    0x00005555555551a7    0x00007ffff73fdf70
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/4xb 0x555555558018
0x555555558018:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0xf8    0xdc    0x04    0x00    0x48    0x65    0x0a    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558018`. That is the place that we call `Door`. It puts the number `0` into the memory at `[Door]`. That fills 4 bytes. Before, the memory at `[Door]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x555555555175` and is now `0x55555555517f`. The instruction is 10 bytes long (`c7 05 99 2e 00 00 00 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558018` (`Door`): `01 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 76 of 84, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555517f <Leave_Door.Leave_Door_Open+10>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
* rsp 0x7ffff73fde90     0x7ffff73fde90       * rip    0x5555555551a7     <Work.Work_Next+35>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde90:    0x00007ffff73fdf70    0x00007ffff7ca3f1a
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0xf8    0xdc    0x04    0x00    0x48    0x65    0x0a    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551a7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7ffff73fde88` and is now `0x7ffff73fde90`. `rip` was `0x55555555517f` and is now `0x5555555551a7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7ffff73fde88`. There stood `a7 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 77 of 84, line 90: `jmp .Work_Next`

*next coin*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <Work.Work_Next+35>:    jmp    0x555555555184 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde90     0x7ffff73fde90       * rip    0x555555555184     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde90:    0x00007ffff73fdf70    0x00007ffff7ca3f1a
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2b    0xa0    0x02    0x00    0x15    0xa2    0x0c    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Work_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551a7` and is now `0x555555555184`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 84, line 83: `call Enter_Door`

*wait until nobody is inside*

```text
(gdb) x/i $rip
=> 0x555555555184 <Work.Work_Next>:    call   0x555555555160 <Enter_Door.Enter_Door_Try>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x6062e            394798                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff73fe6c0     140737341548224
* rsp 0x7ffff73fde88     0x7ffff73fde88       * rip    0x555555555160     <Enter_Door.Enter_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde88:    0x0000555555555189    0x00007ffff73fdf70
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0x2b    0xa0    0x02    0x00    0x15    0xa2    0x0c    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555189`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Enter_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7ffff73fde90` and is now `0x7ffff73fde88`. `rip` was `0x555555555184` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7ffff73fde88`, holds `89 51 55 55 55 55 00 00`. As a number that is `0x555555555189`.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-57
(gdb) continue
```

#### Step 79 of 84, line 92: `call Leave_Door`

*let the others in*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <Work.Work_Empty>:    call   0x555555555175 <Leave_Door.Leave_Door_Open>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
* rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x555555555175     <Leave_Door.Leave_D…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x00005555555551ae    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ae`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Leave_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7ffff7bfee90` and is now `0x7ffff7bfee88`. `rip` was `0x5555555551a9` and is now `0x555555555175`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7ffff7bfee88`, holds `ae 51 55 55 55 55 00 00`. As a number that is `0x5555555551ae`.

#### Step 80 of 84, line 68: `mov dword [Door], 0`

*0 means open*

```text
(gdb) x/i $rip
=> 0x555555555175 <Leave_Door.Leave_Door_Open>:    mov    DWORD PTR [rip+0x2e99],0x0        # 0x555555558018
(gdb) x/4xb 0x555555558018
0x555555558018:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee88     0x7ffff7bfee88       * rip    0x55555555517f     <Leave_Door.Leave_D…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee88:    0x00005555555551ae    0x00007ffff7bfef70
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
(gdb) x/4xb 0x555555558018
0x555555558018:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558018`. That is the place that we call `Door`. It puts the number `0` into the memory at `[Door]`. That fills 4 bytes. Before, the memory at `[Door]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x555555555175` and is now `0x55555555517f`. The instruction is 10 bytes long (`c7 05 99 2e 00 00 00 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558018` (`Door`) were `01 00 00 00` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 81 of 84, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555517f <Leave_Door.Leave_Door_Open+10>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
* rsp 0x7ffff7bfee90     0x7ffff7bfee90       * rip    0x5555555551ae     <Work.Work_Empty+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee90:    0x00007ffff7bfef70    0x00007ffff7ca3f1a
0x7ffff7bfeea0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ae`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7ffff7bfee88` and is now `0x7ffff7bfee90`. `rip` was `0x55555555517f` and is now `0x5555555551ae`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7ffff7bfee88`. There stood `ae 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 82 of 84, line 93: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Work.Work_Empty+5>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee90     0x7ffff7bfee90       * rip    0x5555555551b0     <Work.Work_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee90:    0x00007ffff7bfef70    0x00007ffff7ca3f1a
0x7ffff7bfeea0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeec0:    0xffffffffffffff40    0x0000000000000000
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551ae` and is now `0x5555555551b0`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 84, line 95: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <Work.Work_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
[Thread 0x7ffff73fe6c0 (LWP 89177) exited]
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
* rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x5555555551b4     <Work.Work_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7ffff7bfee90`. The processor calculates 0x7ffff7bfee90 + 8 = 0x7ffff7bfee98 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7ffff7bfee90` and is now `0x7ffff7bfee98`. `rip` was `0x5555555551b0` and is now `0x5555555551b4`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 84 of 84, line 96: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <Work.Work_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe620     140737488348704        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe727     140737488348967        fs_base 0x7ffff7bff6c0     140737349940928
* rsp 0x7ffff7bfeea0     0x7ffff7bfeea0       * rip    0x7ffff7ca3f1a     <start_thread+762>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfeea0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeec0:    0xffffffffffffff40    0x0000000000000000
0x7ffff7bfeed0:    0x0000000000000021    0x00007ffff7bff6c0
(gdb) x/31xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7ca3f1a`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7ffff7bfee98` and is now `0x7ffff7bfeea0`. `rip` was `0x5555555551b4` and is now `0x7ffff7ca3f1a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7ffff7bfee98`. There stood `1a 3f ca f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `halves.asm`: the source code

```nasm
;
; FILE: halves.asm
;
; DESCRIPTION:
; Two threads share the work.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern pthread_create                                           ; starts a thread
extern pthread_join                                             ; waits for a thread

global main                                                     ; let the linker see main

HALF                          equ 1000000                       ; numbers for each thread

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Sums:
  dq        0, 0                                                ; one sum for each thread
Text:
  db        "sum %lld", 10, 0                                   ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds one half of the numbers.
;
; @details Half 0 begins at 0, half 1 begins in the middle.
;
; @param   rdi  number of the half
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r11d, edi                                           ; keep the number of the half
  imul      r10d, edi, HALF                                     ; here begins this half
  mov       ecx, HALF                                           ; so many numbers
  xor       eax, eax                                            ; nothing is added yet
.Work_Next:
  add       rax, r10                                            ; add one number
  inc       r10d                                                ; go to the next one
  dec       ecx                                                 ; one number less
  jnz       .Work_Next                                          ; repeat for all
  lea       r10, [Sums]                                         ; load address of the sums
  mov       [r10+r11*8], rax                                    ; store our own sum
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rdi  address of the function
; @param   rsi  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 24                                             ; room for the name of the thread
  mov       rdx, rdi                                            ; place 3: the function
  mov       rcx, rsi                                            ; place 4: the number for it
  mov       rdi, rsp                                            ; place 1: room for the name
  xor       esi, esi                                            ; place 2: nothing special
  call      pthread_create wrt ..plt                            ; ask Linux
  mov       rax, [rsp]                                          ; load the name
.Start_Thread_Pop_Registers:
  add       rsp, 24                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rdi  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  xor       esi, esi                                            ; we don't need its answer
  call      pthread_join wrt ..plt                              ; wait
.Wait_For_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Adds the numbers from 0 to 1999999 in two halves.
;
; @details Each thread has a sum of its own, so nobody has to wait.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rdi, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rdi, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rdi, [Text]                                         ; load address of the line
  mov       rsi, [Sums]                                         ; load the first sum
  add       rsi, [Sums+8]                                       ; add the second one
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 15       | `extern pthread_create`                                   | `pthread_create` is not in this file. The linker finds it in a library. |
| 16       | `extern pthread_join`                                     | `pthread_join` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `HALF equ 1000000`                                        | It gives a number a name: `HALF` means `1000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Sums:`                                                   | A name for the memory that follows. In the code, `Sums` is the address of its first byte, and `[Sums]` is what lies there. |
| 28       | `dq 0, 0`                                                 | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 29       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 30       | `db "sum %lld", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `Work:`                                                   | The function `Work` begins here. What it does: Adds one half of the numbers. |
| 47       | `.Work_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Start`. |
| 48       | `mov r11d, edi`                                           | It copies the number in `edi` into `r11d`. `edi` keeps its number, the old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 49       | `imul r10d, edi, HALF`                                    | It multiplies the number in `edi` by the number `HALF` (that is 1000000) and puts the product into `r10d`. Writing to `r10d` sets the upper half of `r10` to 0. CF and OF become 1 if the product does not fit. |
| 50       | `mov ecx, HALF`                                           | It puts the number `HALF` (that is 1000000) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 51       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 52       | `.Work_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Next`. |
| 53       | `add rax, r10`                                            | It adds the number in `r10` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 54       | `inc r10d`                                                | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 55       | `dec ecx`                                                 | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `jnz .Work_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Work_Next`. If no, it simply goes on with the next line. |
| 57       | `lea r10, [Sums]`                                         | It works out the address of `Sums` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `mov [r10+r11*8], rax`                                    | It copies the number in `rax` into the memory at the address in `r10` plus `r11` times 8 (8 bytes). The old number there is gone. No flag changes. |
| 59       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 60       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 71       | `Start_Thread:`                                           | The function `Start_Thread` begins here. What it does: Starts a function as a thread of its own. |
| 72       | `.Start_Thread_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Push_Registers`. |
| 73       | `sub rsp, 24`                                             | It makes `rsp` 24 smaller. That takes 24 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 74       | `mov rdx, rdi`                                            | It copies the number in `rdi` into `rdx`. `rdi` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 75       | `mov rcx, rsi`                                            | It copies the number in `rsi` into `rcx`. `rsi` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 76       | `mov rdi, rsp`                                            | It copies the number in `rsp` into `rdi`. `rsp` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 77       | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 78       | `call pthread_create wrt ..plt`                           | It calls the function `pthread_create`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `pthread_create`. When `pthread_create` is done, its `ret` comes back to the next line. What `pthread_create` does: starts a thread. The words `wrt ..plt` let the linker find it in a library. |
| 79       | `mov rax, [rsp]`                                          | It goes to the memory at the address in `rsp`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 80       | `.Start_Thread_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Pop_Registers`. |
| 81       | `add rsp, 24`                                             | It adds 24 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 82       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 92       | `Wait_For:`                                               | The function `Wait_For` begins here. What it does: Waits until a thread is at its end. |
| 93       | `.Wait_For_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Push_Registers`. |
| 94       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 95       | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 96       | `call pthread_join wrt ..plt`                             | It calls the function `pthread_join`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `pthread_join`. When `pthread_join` is done, its `ret` comes back to the next line. What `pthread_join` does: waits for a thread. The words `wrt ..plt` let the linker find it in a library. |
| 97       | `.Wait_For_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Pop_Registers`. |
| 98       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 99       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 109      | `main:`                                                   | The function `main` begins here. What it does: Adds the numbers from 0 to 1999999 in two halves. |
| 110      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 111      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 112      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 113      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 114      | `lea rdi, [Work]`                                         | It works out the address of `Work` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 115      | `mov esi, 0`                                              | It puts the number 0 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 116      | `call Start_Thread`                                       | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 117      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 118      | `lea rdi, [Work]`                                         | It works out the address of `Work` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 119      | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 120      | `call Start_Thread`                                       | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 121      | `mov r12, rax`                                            | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 122      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 123      | `call Wait_For`                                           | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 124      | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 125      | `call Wait_For`                                           | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 126      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 127      | `mov rsi, [Sums]`                                         | It goes to the memory at the place that is called `Sums`, reads 8 bytes and copies them into `rsi`. The memory keeps its number. The old number in `rsi` is gone. No flag changes. |
| 128      | `add rsi, [Sums+8]`                                       | It adds the number in memory at the address of `Sums` plus 8 to `rsi` (8 bytes). The sum stays in `rsi`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 129      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 130      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 131      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 132      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 133      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 134      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 135      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 136      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 142      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `halves` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK064
$ nasm -f elf64 halves.asm
$ gcc halves.o -o halves
$ gdb -q ./halves
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551b6 in main ()
(gdb) x/i $rip
=> 0x5555555551b6 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 64 halves
```

> **This program has more than one thread.** While you do one step, the other thread works, too, and the system decides who comes first. So your steps can come in another order than ours, and a loop that waits can turn more often or less often. That is not a mistake. It is exactly what this lesson is about. Go by the line that `x/i $rip` shows, and find its words in the steps of the book.

#### Step 1 of 69, line 111: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551b7     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
0x7fffffffe8a0:    0x00007fffffffe8e0    0x00007ffff7fe2d46
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe878` becomes `0x7fffffffe870`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x5555555551b6` and is now `0x5555555551b7`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe870`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 69, line 112: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x5555555551b9     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
0x7fffffffe898:    0x00005555555551b6    0x00007fffffffe8e0
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe870` becomes `0x7fffffffe868`. Then the number `0x7fffffffe9a8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe868`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe868`, holds `a8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9a8`.

#### Step 3 of 69, line 113: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551bd     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe868`. The processor calculates 0x7fffffffe868 − 8 = 0x7fffffffe860 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe860`. `rip` was `0x5555555551b9` and is now `0x5555555551bd`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 69, line 114: `lea rdi, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main+7>:    lea    rdi,[rip+0xffffffffffffff9c]        # 0x555555555160 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
* rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551c4     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555160` goes into `rdi`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555555160`. `rip` was `0x5555555551bd` and is now `0x5555555551c4`. The instruction is 7 bytes long (`48 8d 3d 9c ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 69, line 115: `mov esi, 0`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <main+14>:    mov    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551c9     <main+19>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It puts the number `0` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe9a8` (with a sign that is -5720). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe9a8` and is now `0x0`. `rip` was `0x5555555551c4` and is now `0x5555555551c9`. The instruction is 5 bytes long (`be 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 69, line 116: `call Start_Thread`

*start the first one*

```text
(gdb) x/i $rip
=> 0x5555555551c9 <main+19>:    call   0x555555555189 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x555555555189     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00005555555551ce    0x0000000000000000
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ce`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe858`. `rip` was `0x5555555551c9` and is now `0x555555555189`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe858`, holds `ce 51 55 55 55 55 00 00`. As a number that is `0x5555555551ce`.

#### Step 7 of 69, line 73: `sub rsp, 24`

*room for the name of the thread*

```text
(gdb) x/i $rip
=> 0x555555555189 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x55555555518d     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551ce
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe858`. The processor calculates 0x7fffffffe858 − 24 = 0x7fffffffe840 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe840`. `rip` was `0x555555555189` and is now `0x55555555518d`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 69, line 74: `mov rdx, rdi`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x55555555518d <Start_Thread.Start_Thread_Push_Registers+4>:    mov    rdx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
* rdx 0x555555555160     93824992235872         r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555190     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551ce
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rdx`. The number is `0x555555555160`. Before, `rdx` held `0x7fffffffe9b8`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x7fffffffe9b8` and is now `0x555555555160`. `rip` was `0x55555555518d` and is now `0x555555555190`. The instruction is 3 bytes long (`48 89 fa`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 69, line 75: `mov rcx, rsi`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x555555555190 <Start_Thread.Start_Thread_Push_Registers+7>:    mov    rcx,rsi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555193     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551ce
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsi` into `rcx`. The number is `0`. Before, `rcx` held `0x555555557db0`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x555555557db0` and is now `0x0`. `rip` was `0x555555555190` and is now `0x555555555193`. The instruction is 3 bytes long (`48 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 69, line 76: `mov rdi, rsp`

*place 1: room for the name*

```text
(gdb) x/i $rip
=> 0x555555555193 <Start_Thread.Start_Thread_Push_Registers+10>:    mov    rdi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe840     140737488349248        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555196     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551ce
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdi`. The number is `0x7fffffffe840`. Before, `rdi` held `0x555555555160`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555555160` and is now `0x7fffffffe840`. `rip` was `0x555555555193` and is now `0x555555555196`. The instruction is 3 bytes long (`48 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 69, line 77: `xor esi, esi`

*place 2: nothing special*

```text
(gdb) x/i $rip
=> 0x555555555196 <Start_Thread.Start_Thread_Push_Registers+13>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe840     140737488349248        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555198     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551ce
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 69, line 78: `call pthread_create wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x555555555198 <Start_Thread.Start_Thread_Push_Registers+15>:    call   0x555555555040 <pthread_create@plt>
(gdb) nexti
[New Thread 0x7ffff7bff6c0 (LWP 89178)]
(gdb) info registers
* rax 0x0                0                    * r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x0                0                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ca4768     140737350616936      * r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x55555555519d     <Start_Thread.Start…   gs_base 0x0                0
* r8  0x7ffff7bff6c0     140737349940928      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551ce
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_create wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rcx` was `0x0` and is now `0x7ffff7ca4768`. `rdx` was `0x555555555160` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe758`. `rdi` was `0x7fffffffe840` and is now `0x7fffffffe760`. `r8` was `0x7ffff7e12680` and is now `0x7ffff7bff6c0`. `r9` was `0x7ffff7e13fa0` and is now `0x7fffffffe757`. `r10` was `0x0` and is now `0x8`. `r11` was `0x203` and is now `0x246`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`e8 a3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 69, line 79: `mov rax, [rsp]`

*load the name*

```text
(gdb) x/i $rip
=> 0x55555555519d <Start_Thread.Start_Thread_Push_Registers+20>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x7fffffffe840
0x7fffffffe840:    0xc0    0xf6    0xbf    0xf7    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x5555555551a1     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551ce
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe840
0x7fffffffe840:    0xc0    0xf6    0xbf    0xf7    0xff    0x7f    0x00    0x00
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe840`. That is the address: `0x7fffffffe840`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ffff7bff6c0`. Before, `rax` held `0`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ffff7bff6c0`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe840`: `c0 f6 bf f7 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ffff7bff6c0`.

#### Step 14 of 69, line 81: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x5555555551a5     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00005555555551ce    0x0000000000000000
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe840`. The processor calculates 0x7fffffffe840 + 24 = 0x7fffffffe858 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe840` and is now `0x7fffffffe858`. `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 69, line 82: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551ce     <main+24>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ce`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe860`. `rip` was `0x5555555551a5` and is now `0x5555555551ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe858`. There stood `ce 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 69, line 117: `mov rbx, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main+24>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
* rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551d1     <main+27>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ffff7bff6c0`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7ffff7bff6c0`. `rip` was `0x5555555551ce` and is now `0x5555555551d1`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 69, line 118: `lea rdi, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <main+27>:    lea    rdi,[rip+0xffffffffffffff88]        # 0x555555555160 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
* rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551d8     <main+34>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555160` goes into `rdi`.
- **Registers:**  `rdi` was `0x7fffffffe760` and is now `0x555555555160`. `rip` was `0x5555555551d1` and is now `0x5555555551d8`. The instruction is 7 bytes long (`48 8d 3d 88 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 69, line 119: `mov esi, 1`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main+34>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551dd     <main+39>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe758` (with a sign that is -6312). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe758` and is now `0x1`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 69, line 120: `call Start_Thread`

*start the second one*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main+39>:    call   0x555555555189 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x555555555189     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00005555555551e2    0x0000000000000000
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551e2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe858`. `rip` was `0x5555555551dd` and is now `0x555555555189`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe858`, holds `e2 51 55 55 55 55 00 00`. As a number that is `0x5555555551e2`.

#### Step 20 of 69, line 73: `sub rsp, 24`

*room for the name of the thread*

```text
(gdb) x/i $rip
=> 0x555555555189 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x55555555518d     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551e2
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe858`. The processor calculates 0x7fffffffe858 − 24 = 0x7fffffffe840 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe840`. `rip` was `0x555555555189` and is now `0x55555555518d`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 69, line 74: `mov rdx, rdi`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x55555555518d <Start_Thread.Start_Thread_Push_Registers+4>:    mov    rdx,rdi
(gdb) stepi
[Thread 0x7ffff7bff6c0 (LWP 89178) exited]
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
* rdx 0x555555555160     93824992235872         r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555190     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551e2
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rdx`. The number is `0x555555555160`. Before, `rdx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x555555555160`. `rip` was `0x55555555518d` and is now `0x555555555190`. The instruction is 3 bytes long (`48 89 fa`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 69, line 75: `mov rcx, rsi`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x555555555190 <Start_Thread.Start_Thread_Push_Registers+7>:    mov    rcx,rsi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555193     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551e2
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsi` into `rcx`. The number is `1`. Before, `rcx` held `0x7ffff7ca4768`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffff7ca4768` and is now `0x1`. `rip` was `0x555555555190` and is now `0x555555555193`. The instruction is 3 bytes long (`48 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 69, line 76: `mov rdi, rsp`

*place 1: room for the name*

```text
(gdb) x/i $rip
=> 0x555555555193 <Start_Thread.Start_Thread_Push_Registers+10>:    mov    rdi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe840     140737488349248        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555196     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551e2
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdi`. The number is `0x7fffffffe840`. Before, `rdi` held `0x555555555160`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555555160` and is now `0x7fffffffe840`. `rip` was `0x555555555193` and is now `0x555555555196`. The instruction is 3 bytes long (`48 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 69, line 77: `xor esi, esi`

*place 2: nothing special*

```text
(gdb) x/i $rip
=> 0x555555555196 <Start_Thread.Start_Thread_Push_Registers+13>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe840     140737488349248        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555198     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551e2
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `1`.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 69, line 78: `call pthread_create wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x555555555198 <Start_Thread.Start_Thread_Push_Registers+15>:    call   0x555555555040 <pthread_create@plt>
(gdb) nexti
[New Thread 0x7ffff73fe6c0 (LWP 89179)]
(gdb) info registers
* rax 0x0                0                      r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x55555555519d     <Start_Thread.Start…   gs_base 0x0                0
* r8  0x7ffff73fe6c0     140737341548224      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff73fe6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551e2
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_create wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7bff6c0` and is now `0x0`. `rcx` was `0x1` and is now `0x7ffff7ca4768`. `rdx` was `0x555555555160` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe758`. `rdi` was `0x7fffffffe840` and is now `0x7fffffffe760`. `r8` was `0x7ffff7bff6c0` and is now `0x7ffff73fe6c0`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`e8 a3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 69, line 79: `mov rax, [rsp]`

*load the name*

```text
(gdb) x/i $rip
=> 0x55555555519d <Start_Thread.Start_Thread_Push_Registers+20>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x7fffffffe840
0x7fffffffe840:    0xc0    0xe6    0x3f    0xf7    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x5555555551a1     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x00007ffff73fe6c0    0x0000000000000000
0x7fffffffe850:    0x0000000000000000    0x00005555555551e2
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe840
0x7fffffffe840:    0xc0    0xe6    0x3f    0xf7    0xff    0x7f    0x00    0x00
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe840`. That is the address: `0x7fffffffe840`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ffff73fe6c0`. Before, `rax` held `0`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ffff73fe6c0`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe840`: `c0 e6 3f f7 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ffff73fe6c0`.

#### Step 27 of 69, line 81: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x5555555551a5     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00005555555551e2    0x0000000000000000
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe840`. The processor calculates 0x7fffffffe840 + 24 = 0x7fffffffe858 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe840` and is now `0x7fffffffe858`. `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 69, line 82: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
[Thread 0x7ffff73fe6c0 (LWP 89179) exited]
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551e2     <main+44>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551e2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe860`. `rip` was `0x5555555551a5` and is now `0x5555555551e2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe858`. There stood `e2 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 69, line 121: `mov r12, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x5555555551e2 <main+44>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                    * r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551e5     <main+47>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x7ffff73fe6c0`. Before, `r12` held `0x7fffffffe9a8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffe9a8` and is now `0x7ffff73fe6c0`. `rip` was `0x5555555551e2` and is now `0x5555555551e5`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 69, line 122: `mov rdi, rbx`

*load the first name*

```text
(gdb) x/i $rip
=> 0x5555555551e5 <main+47>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551e8     <main+50>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x7ffff7bff6c0`. Before, `rdi` held `0x7fffffffe760`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe760` and is now `0x7ffff7bff6c0`. `rip` was `0x5555555551e5` and is now `0x5555555551e8`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 69, line 123: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x5555555551e8 <main+50>:    call   0x5555555551a6 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x5555555551a6     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00005555555551ed    0x0000000000000000
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ed`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe858`. `rip` was `0x5555555551e8` and is now `0x5555555551a6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe858`, holds `ed 51 55 55 55 55 00 00`. As a number that is `0x5555555551ed`.

#### Step 32 of 69, line 94: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <Wait_For.Wait_For_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe758     140737488349016        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x5555555551aa     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00005555555551ed
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe858`. The processor calculates 0x7fffffffe858 − 8 = 0x7fffffffe850 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe850`. `rip` was `0x5555555551a6` and is now `0x5555555551aa`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 33 of 69, line 95: `xor esi, esi`

*we don't need its answer*

```text
(gdb) x/i $rip
=> 0x5555555551aa <Wait_For.Wait_For_Push_Registers+4>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe757     140737488349015        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x5555555551ac     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00005555555551ed
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0xffffe758` (with a sign that is -6312).
- **Registers:**  `rsi` was `0x7fffffffe758` and is now `0x0`. `rip` was `0x5555555551aa` and is now `0x5555555551ac`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 69, line 96: `call pthread_join wrt ..plt`

*wait*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Wait_For.Wait_For_Push_Registers+6>:    call   0x555555555050 <pthread_join@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551b1
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x5555555551b1     <Wait_For.Wait_For_…   gs_base 0x0                0
* r8  0x7ffff7bff980     140737349941632      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00005555555551ed
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_join wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff73fe6c0` and is now `0x0`. `rcx` was `0x7ffff7ca4768` and is now `0x7ffff7ffd000`. `rdx` was `0x0` and is now `0x7ffff7bff6c0`. `rsi` was `0x0` and is now `0x7ffff7ffd820`. `rdi` was `0x7ffff7bff6c0` and is now `0x2800000`. `r8` was `0x7ffff73fe6c0` and is now `0x7ffff7bff980`. `r9` was `0x7fffffffe757` and is now `0x7ffff7ffcac0`. `rip` was `0x5555555551ac` and is now `0x5555555551b1`. The instruction is 5 bytes long (`e8 9f fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 69, line 98: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x5555555551b5     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00005555555551ed    0x0000000000000000
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe850`. The processor calculates 0x7fffffffe850 + 8 = 0x7fffffffe858 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe850` and is now `0x7fffffffe858`. `rip` was `0x5555555551b1` and is now `0x5555555551b5`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 69, line 99: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Wait_For.Wait_For_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551ed     <main+55>           gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ed`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe860`. `rip` was `0x5555555551b5` and is now `0x5555555551ed`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe858`. There stood `ed 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 37 of 69, line 124: `mov rdi, r12`

*load the second name*

```text
(gdb) x/i $rip
=> 0x5555555551ed <main+55>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551f0     <main+58>           gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x7ffff73fe6c0`. Before, `rdi` held `0x2800000`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x2800000` and is now `0x7ffff73fe6c0`. `rip` was `0x5555555551ed` and is now `0x5555555551f0`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 69, line 125: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x5555555551f0 <main+58>:    call   0x5555555551a6 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x5555555551a6     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00005555555551f5    0x0000000000000000
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551f5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe858`. `rip` was `0x5555555551f0` and is now `0x5555555551a6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe858`, holds `f5 51 55 55 55 55 00 00`. As a number that is `0x5555555551f5`.

#### Step 39 of 69, line 94: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <Wait_For.Wait_For_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x5555555551aa     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00005555555551f5
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe858`. The processor calculates 0x7fffffffe858 − 8 = 0x7fffffffe850 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe850`. `rip` was `0x5555555551a6` and is now `0x5555555551aa`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 69, line 95: `xor esi, esi`

*we don't need its answer*

```text
(gdb) x/i $rip
=> 0x5555555551aa <Wait_For.Wait_For_Push_Registers+4>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x5555555551ac     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00005555555551f5
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0xf7ffd820` (with a sign that is -134227936).
- **Registers:**  `rsi` was `0x7ffff7ffd820` and is now `0x0`. `rip` was `0x5555555551aa` and is now `0x5555555551ac`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 69, line 96: `call pthread_join wrt ..plt`

*wait*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Wait_For.Wait_For_Push_Registers+6>:    call   0x555555555050 <pthread_join@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x5555555551b1
(gdb) continue
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x5555555551b1     <Wait_For.Wait_For_…   gs_base 0x0                0
* r8  0x7ffff73fe980     140737341548928      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00005555555551f5
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_join wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x7ffff7bff6c0` and is now `0x7ffff73fe6c0`. `rsi` was `0x0` and is now `0x7ffff7ffd820`. `rdi` was `0x7ffff73fe6c0` and is now `0x2800000`. `r8` was `0x7ffff7bff980` and is now `0x7ffff73fe980`. `rip` was `0x5555555551ac` and is now `0x5555555551b1`. The instruction is 5 bytes long (`e8 9f fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 69, line 98: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x5555555551b5     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00005555555551f5    0x0000000000000000
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe850`. The processor calculates 0x7fffffffe850 + 8 = 0x7fffffffe858 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe850` and is now `0x7fffffffe858`. `rip` was `0x5555555551b1` and is now `0x5555555551b5`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 69, line 99: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Wait_For.Wait_For_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551f5     <main+63>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551f5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe860`. `rip` was `0x5555555551b5` and is now `0x5555555551f5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe858`. There stood `f5 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 69, line 126: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main+63>:    lea    rdi,[rip+0x2e24]        # 0x555555558020
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551fc     <main+70>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558020` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x2800000` and is now `0x555555558020`. `rip` was `0x5555555551f5` and is now `0x5555555551fc`. The instruction is 7 bytes long (`48 8d 3d 24 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 69, line 127: `mov rsi, [Sums]`

*load the first sum*

```text
(gdb) x/i $rip
=> 0x5555555551fc <main+70>:    mov    rsi,QWORD PTR [rip+0x2e0d]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x746a4ae6e0       499999500000           r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555203     <main+77>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/8xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Sums`. It copies 8 bytes from the memory at `[Sums]` into `rsi`. The number is `0x746a4ae6e0`. Before, `rsi` held `0x7ffff7ffd820`. That old number is gone now. The memory at `[Sums]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7ffff7ffd820` and is now `0x746a4ae6e0`. `rip` was `0x5555555551fc` and is now `0x555555555203`. The instruction is 7 bytes long (`48 8b 35 0d 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Sums`): `e0 e6 4a 6a 74 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x746a4ae6e0`.

#### Step 46 of 69, line 128: `add rsi, [Sums+8]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x555555555203 <main+77>:    add    rsi,QWORD PTR [rip+0x2e0e]        # 0x555555558018
(gdb) x/8xb 0x555555558018
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x1d1a93addc0      1999999000000          r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555520a     <main+84>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/8xb 0x555555558018
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558018`. That is the place that we call `Sums+8`. `rsi` held `0x746a4ae6e0`. The memory at `[Sums+8]` holds `0x15d3eeff6e0`. The processor calculates 0x746a4ae6e0 + 0x15d3eeff6e0 = 0x1d1a93addc0 and puts the result into `rsi`.
- **Registers:**  `rsi` was `0x746a4ae6e0` and is now `0x1d1a93addc0`. `rip` was `0x555555555203` and is now `0x55555555520a`. The instruction is 7 bytes long (`48 03 35 0e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Sums+8`): `e0 f6 ef 3e 5d 01 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x15d3eeff6e0`.

#### Step 47 of 69, line 129: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555520a <main+84>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x1d1a93addc0      1999999000000          r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555520c     <main+86>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555520a` and is now `0x55555555520c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 69, line 130: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555520c <main+86>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555211
(gdb) continue
(gdb) info registers
* rax 0x12               18                   * r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe660     140737488348768        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555211     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x12`. `rcx` was `0x7ffff7ffd000` and is now `0x0`. `rdx` was `0x7ffff73fe6c0` and is now `0x0`. `rsi` was `0x1d1a93addc0` and is now `0x1`. `rdi` was `0x555555558020` and is now `0x7fffffffe660`. `r8` was `0x7ffff73fe980` and is now `0xa`. `r9` was `0x7ffff7ffcac0` and is now `0x0`. `r10` was `0x8` and is now `0x1010`. `r11` was `0x246` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555520c` and is now `0x555555555211`. The instruction is 5 bytes long (`e8 1f fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 69, line 132: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555211 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe660     140737488348768        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555213     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x555555555211` and is now `0x555555555213`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 69, line 133: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555213 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe660     140737488348768        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555217     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
0x7fffffffe898:    0x00005555555551b6    0x00007fffffffe8e0
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe860`. The processor calculates 0x7fffffffe860 + 8 = 0x7fffffffe868 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe868`. `rip` was `0x555555555213` and is now `0x555555555217`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 69, line 134: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555217 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe660     140737488348768        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555219     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
0x7fffffffe8a0:    0x00007fffffffe8e0    0x00007ffff7fe2d46
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9a8`. Then `rsp` becomes 8 larger: `0x7fffffffe868` becomes `0x7fffffffe870`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `r12` was `0x7ffff73fe6c0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555217` and is now `0x555555555219`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `a8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 69, line 135: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555219 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe660     140737488348768        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x55555555521a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007ffff7c2a601    0x00007fffffffe960
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001f7fc0000
0x7fffffffe898:    0x00005555555551b6    0x00007fffffffe8e0
0x7fffffffe8a8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe870` becomes `0x7fffffffe878`.
- **Registers:**  `rbx` was `0x7ffff7bff6c0` and is now `0x0`. `rsp` was `0x7fffffffe870` and is now `0x7fffffffe878`. `rip` was `0x555555555219` and is now `0x55555555521a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe870`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 69, line 136: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555521a <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe660     140737488348768        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x00007fffffffe960    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001f7fc0000    0x00005555555551b6
0x7fffffffe8a0:    0x00007fffffffe8e0    0x00007ffff7fe2d46
0x7fffffffe8b0:    0x0000000000000000    0x9741065235d39740
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `rip` was `0x55555555521a` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**Once more from the start.** Some lines run only when somebody else calls them, for example the system. Start the program again, and answer `y` if `gdb` asks. It stops at `main`. Then let it run to such a line:

```bash
(gdb) run
(gdb) tbreak *main-86
(gdb) continue
```

#### Step 54 of 69, line 48: `mov r11d, edi`

*keep the number of the half*

```text
(gdb) x/i $rip
=> 0x555555555160 <Work.Work_Start>:    mov    r11d,edi
(gdb) stepi
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397      * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555163     <Work.Work_Start+3>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `r11d`. The number is `0`. Before, `r11d` held 582 (in hex `0x246`). That old number is gone now. `edi` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x246` and is now `0x0`. `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`41 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 69, line 49: `imul r10d, edi, HALF`

*here begins this half*

```text
(gdb) x/i $rip
=> 0x555555555163 <Work.Work_Start+3>:    imul   r10d,edi,0xf4240
(gdb) stepi
[Thread 0x7ffff73fe6c0 (LWP 89192) exited]
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x55555555516a     <Work.Work_Start+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It multiplies with a sign: 0 × 1000000 = 0. The result goes into `r10d`.
- **Registers:**  `r10` was `0x8` and is now `0x0`. `rip` was `0x555555555163` and is now `0x55555555516a`. The instruction is 7 bytes long (`44 69 d7 40 42 0f 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 69, line 50: `mov ecx, HALF`

*so many numbers*

```text
(gdb) x/i $rip
=> 0x55555555516a <Work.Work_Start+10>:    mov    ecx,0xf4240
(gdb) stepi
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
* rcx 0xf4240            1000000                r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x55555555516f     <Work.Work_Start+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It puts the number 1000000 (in hex `0xf4240`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xf7ca3d7d`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ffff7ca3d7d` and is now `0xf4240`. `rip` was `0x55555555516a` and is now `0x55555555516f`. The instruction is 5 bytes long (`b9 40 42 0f 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 69, line 51: `xor eax, eax`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x55555555516f <Work.Work_Start+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0xf4240            1000000                r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555171     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55555160`.
- **Registers:**  `rax` was `0x555555555160` and is now `0x0`. `rip` was `0x55555555516f` and is now `0x555555555171`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 69, line 53: `add rax, r10`

*add one number*

```text
(gdb) x/i $rip
=> 0x555555555171 <Work.Work_Next>:    add    rax,r10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0xf4240            1000000                r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555174     <Work.Work_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rax` held `0`. `r10` holds `0`. The processor calculates 0 + 0 = 0 and puts the result into `rax`.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 69, line 54: `inc r10d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555174 <Work.Work_Next+3>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x1                1                      ss     0x2b               43
  rcx 0xf4240            1000000                r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555177     <Work.Work_Next+6>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 69, line 55: `dec ecx`

*one number less*

```text
(gdb) x/i $rip
=> 0x555555555177 <Work.Work_Next+6>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1                1                      ss     0x2b               43
* rcx 0xf423f            999999                 r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555179     <Work.Work_Next+8>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `ecx` held 1000000 (in hex `0xf4240`). `dec` subtracts 1, and now it holds 999999 (in hex `0xf423f`).
- **Registers:**  `rcx` was `0xf4240` and is now `0xf423f`. `rip` was `0x555555555177` and is now `0x555555555179`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 69, line 56: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Work.Work_Next+8>:    jne    0x555555555171 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1                1                      ss     0x2b               43
  rcx 0xf423f            999999                 r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555171     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 69, line 53: `add rax, r10`

*add one number*

```text
(gdb) x/i $rip
=> 0x555555555171 <Work.Work_Next>:    add    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1                1                      ss     0x2b               43
  rcx 0xf423f            999999                 r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555174     <Work.Work_Next+3>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `rax` held `0`. `r10` holds `1`. The processor calculates 0 + 1 = 1 and puts the result into `rax`.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 69, line 54: `inc r10d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555174 <Work.Work_Next+3>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x2                2                      ss     0x2b               43
  rcx 0xf423f            999999                 r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555177     <Work.Work_Next+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `r10d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r10` was `0x1` and is now `0x2`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 69, line 55: `dec ecx`

*one number less*

```text
(gdb) x/i $rip
=> 0x555555555177 <Work.Work_Next+6>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x2                2                      ss     0x2b               43
* rcx 0xf423e            999998                 r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555179     <Work.Work_Next+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `ecx` held 999999 (in hex `0xf423f`). `dec` subtracts 1, and now it holds 999998 (in hex `0xf423e`).
- **Registers:**  `rcx` was `0xf423f` and is now `0xf423e`. `rip` was `0x555555555177` and is now `0x555555555179`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 69, line 56: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Work.Work_Next+8>:    jne    0x555555555171 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x2                2                      ss     0x2b               43
  rcx 0xf423e            999998                 r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555171     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-59
(gdb) continue
```

#### Step 66 of 69, line 57: `lea r10, [Sums]`

*load address of the sums*

```text
(gdb) x/i $rip
=> 0x55555555517b <Work.Work_Next+10>:    lea    r10,[rip+0x2e8e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x746a4ae6e0       499999500000           r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555182     <Work.Work_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r10`. This is the address of `Sums`.
- **Registers:**  `r10` was `0xf4240` and is now `0x555555558010`. `rip` was `0x55555555517b` and is now `0x555555555182`. The instruction is 7 bytes long (`4c 8d 15 8e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 69, line 58: `mov [r10+r11*8], rax`

*store our own sum*

```text
(gdb) x/i $rip
=> 0x555555555182 <Work.Work_Next+17>:    mov    QWORD PTR [r10+r11*8],rax
(gdb) x/8xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x746a4ae6e0       499999500000           r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555186     <Work.Work_Next+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/8xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555558010` and `r11` holds `0`. It calculates `r10+r11*8` and gets `0x555555558010`. That is the place that we call `Sums`. It copies 8 bytes from `rax` into the memory at `[r10+r11*8]`. The number is `0x746a4ae6e0`. Before, the memory at `[r10+r11*8]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555182` and is now `0x555555555186`. The instruction is 4 bytes long (`4b 89 04 da`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Sums`) were `00 00 00 00 00 00 00 00` and are now `e0 e6 4a 6a 74 00 00 00`. The lowest byte stands first. As a number that is `0x746a4ae6e0`.

#### Step 68 of 69, line 59: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555186 <Work.Work_Next+21>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555188     <Work.Work_Next+23>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x6a4ae6e0`.
- **Registers:**  `rax` was `0x746a4ae6e0` and is now `0x0`. `rip` was `0x555555555186` and is now `0x555555555188`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 69, line 60: `ret`

*the thread ends here*

```text
(gdb) x/i $rip
=> 0x555555555188 <Work.Work_Next+23>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe650     140737488348752        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe757     140737488349015        fs_base 0x7ffff7bff6c0     140737349940928
* rsp 0x7ffff7bfeea0     0x7ffff7bfeea0       * rip    0x7ffff7ca3f1a     <start_thread+762>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfeea0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeec0:    0xffffffffffffff40    0x0000000000000000
0x7ffff7bfeed0:    0x0000000000000021    0x00007ffff7bff6c0
(gdb) x/26xb 0x555555558010
0x555555558010:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x555555558018:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x555555558020:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x555555558028:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7ca3f1a`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7ffff7bfee98` and is now `0x7ffff7bfeea0`. `rip` was `0x555555555188` and is now `0x7ffff7ca3f1a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7ffff7bfee98`. There stood `1a 3f ca f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**This page shows the steps 6 to 84 of the 84 steps of `door`.** You find all of them in the extra book [45-threads.pdf](../textbook/steps/45-threads.pdf).

---

## More Programs

The extra book [45-threads.pdf](../textbook/steps/45-threads.pdf) shows the steps of the other programs of this chapter, too: `broken` (36), `fixed` (36), `loading` (59), `order` (36), `thirds` (90).

[Back to Week 64](WEEK064.md)
