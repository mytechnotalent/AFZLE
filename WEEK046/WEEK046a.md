# Week 46a: Every Line and Every Step in GDB

This is the second notebook of [Week 46](WEEK046.md), *Project: A Text Adventure, the Engine and the Loop of Every Game*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 45a](../WEEK045/WEEK045a.md) has stopped. There you also find the source code of `adventure`, and the way into `gdb`.

#### Step 61 of 752, line 270: `mov edi, 0`

*way to the north*

```text
(gdb) x/i $rip
=> 0x555555555291 <Obey.Obey_Push_Registers+16>:    mov    edi,0x0
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555296     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It puts the number `0` into `edi`. That fills 4 bytes. Before, `edi` held 110 (in hex `0x6e`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x6e` and is now `0x0`. `rip` was `0x555555555291` and is now `0x555555555296`. The instruction is 5 bytes long (`bf 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 752, line 271: `cmp eax, 'n'`

*north?*

```text
(gdb) x/i $rip
=> 0x555555555296 <Obey.Obey_Push_Registers+21>:    cmp    eax,0x6e
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555299     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number 110 (in hex `0x6e`). Secretly it subtracts: 110 − 110 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555296` and is now `0x555555555299`. The instruction is 3 bytes long (`83 f8 6e`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 752, line 272: `je .Obey_Walk`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555555299 <Obey.Obey_Push_Registers+24>:    je     0x5555555552d5 <Obey.Obey_Walk>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555552d5     <Obey.Obey_Walk>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Obey_Walk`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555299` and is now `0x5555555552d5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 752, line 292: `call Walk`

*go there*

```text
(gdb) x/i $rip
=> 0x5555555552d5 <Obey.Obey_Walk>:    call   0x55555555523a <Walk.Walk_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x55555555523a     <Walk.Walk_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555552da`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Walk`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe960` and is now `0x7fffffffe958`. `rip` was `0x5555555552d5` and is now `0x55555555523a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe958`, holds `da 52 55 55 55 55 00 00`. As a number that is `0x5555555552da`.

#### Step 65 of 752, line 230: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555523a <Walk.Walk_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555523b     <Walk.Walk_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe958` becomes `0x7fffffffe950`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe950`. `rip` was `0x55555555523a` and is now `0x55555555523b`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe950`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 66 of 752, line 231: `mov ebx, edi`

*keep the way*

```text
(gdb) x/i $rip
=> 0x55555555523b <Walk.Walk_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555523d     <Walk.Walk_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555523b` and is now `0x55555555523d`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 752, line 232: `mov edi, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x55555555523d <Walk.Walk_Push_Registers+3>:    mov    edi,DWORD PTR [rip+0x2f91]        # 0x5555555581d4
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555243     <Walk.Walk_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555555581d4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `edi`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[Place]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555523d` and is now `0x555555555243`. The instruction is 6 bytes long (`8b 3d 91 2f 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581d4` (`Place`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 68 of 752, line 233: `call Find_Room`

*get its address*

```text
(gdb) x/i $rip
=> 0x555555555243 <Walk.Walk_Push_Registers+9>:    call   0x555555555160 <Find_Room.Find_Room_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x555555555160     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000555555555248    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555248`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Find_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe950` and is now `0x7fffffffe948`. `rip` was `0x555555555243` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe948`, holds `48 52 55 55 55 55 00 00`. As a number that is `0x555555555248`.

#### Step 69 of 752, line 117: `mov eax, edi`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555160 <Find_Room.Find_Room_Calculate>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x555555555162     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000555555555248    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is `0`. Before, `eax` held 110 (in hex `0x6e`). That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x6e` and is now `0x0`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 752, line 118: `imul eax, ROOM_SIZE`

*how far behind the first one?*

```text
(gdb) x/i $rip
=> 0x555555555162 <Find_Room.Find_Room_Calculate+2>:    imul   eax,eax,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x555555555165     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000555555555248    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** It multiplies with a sign: 0 × 32 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`6b c0 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 752, line 119: `lea rcx, [Rooms]`

*load address of the first one*

```text
(gdb) x/i $rip
=> 0x555555555165 <Find_Room.Find_Room_Calculate+5>:    lea    rcx,[rip+0x2fa8]        # 0x555555558114
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x55555555516c     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000555555555248    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558114` goes into `rcx`. This is the address of `Rooms`.
- **Registers:**  `rcx` was `0x7ffff7ca0506` and is now `0x555555558114`. `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`48 8d 0d a8 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 752, line 120: `add rax, rcx`

*add the distance*

```text
(gdb) x/i $rip
=> 0x55555555516c <Find_Room.Find_Room_Calculate+12>:    add    rax,rcx
(gdb) stepi
(gdb) info registers
* rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x55555555516f     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000555555555248    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** `rax` held `0`. `rcx` holds `0x555555558114`. The processor calculates 0 + 0x555555558114 = 0x555555558114 and puts the result into `rax`.
- **Registers:**  `rax` was `0x0` and is now `0x555555558114`. `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`48 01 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 752, line 121: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555516f <Find_Room.Find_Room_Calculate+15>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555248     <Walk.Walk_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555248`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe948` and is now `0x7fffffffe950`. `rip` was `0x55555555516f` and is now `0x555555555248`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe948`. There stood `48 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 74 of 752, line 234: `mov ebx, [rax+WAYS+rbx*4]`

*where does this way go?*

```text
(gdb) x/i $rip
=> 0x555555555248 <Walk.Walk_Push_Registers+14>:    mov    ebx,DWORD PTR [rax+rbx*4+0x10]
(gdb) x/4xb 0x555555558124
0x555555558124:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555524c     <Walk.Walk_Check>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
(gdb) x/4xb 0x555555558124
0x555555558124:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558114` and `rbx` holds `0`. It calculates `rax+rbx*4+0x10` and gets `0x555555558124`. That is the place that we call `Rooms+16`. It copies 4 bytes from the memory at `[rax+WAYS+rbx*4]` into `ebx`. The number is `1`. Before, `ebx` held `0`. That old number is gone now. The memory at `[rax+WAYS+rbx*4]` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555555248` and is now `0x55555555524c`. The instruction is 4 bytes long (`8b 5c 98 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558124` (`Rooms+16`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 75 of 752, line 236: `lea rdi, [Say_Wall]`

*expect a wall*

```text
(gdb) x/i $rip
=> 0x55555555524c <Walk.Walk_Check>:    lea    rdi,[rip+0x2ffb]        # 0x55555555824e
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x55555555824e     93824992248398         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555253     <Walk.Walk_Check+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555824e` goes into `rdi`. This is the address of `Say_Wall`.
- **Registers:**  `rdi` was `0x0` and is now `0x55555555824e`. `rip` was `0x55555555524c` and is now `0x555555555253`. The instruction is 7 bytes long (`48 8d 3d fb 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 752, line 237: `cmp ebx, NO_WAY`

*is there no way?*

```text
(gdb) x/i $rip
=> 0x555555555253 <Walk.Walk_Check+7>:    cmp    ebx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555824e     93824992248398         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555256     <Walk.Walk_Check+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `0xffffffff`. Secretly it subtracts: 1 − -1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555253` and is now `0x555555555256`. The instruction is 3 bytes long (`83 fb ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 752, line 238: `je .Walk_Say`

*right, say it*

```text
(gdb) x/i $rip
=> 0x555555555256 <Walk.Walk_Check+10>:    je     0x55555555527a <Walk.Walk_Say>
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555824e     93824992248398         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555258     <Walk.Walk_Check+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555256` and is now `0x555555555258`. The instruction is 2 bytes long (`74 22`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 752, line 239: `cmp ebx, GOAL`

*is it the locked room?*

```text
(gdb) x/i $rip
=> 0x555555555258 <Walk.Walk_Check+12>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555824e     93824992248398         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555525b     <Walk.Walk_Check+15>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555258` and is now `0x55555555525b`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 752, line 240: `jne .Walk_Go`

*no, go on*

```text
(gdb) x/i $rip
=> 0x55555555525b <Walk.Walk_Check+15>:    jne    0x55555555526d <Walk.Walk_Go>
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555824e     93824992248398         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555526d     <Walk.Walk_Go>      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Walk_Go`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555525b` and is now `0x55555555526d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 752, line 245: `mov [Place], ebx`

*the player is in the new room*

```text
(gdb) x/i $rip
=> 0x55555555526d <Walk.Walk_Go>:    mov    DWORD PTR [rip+0x2f61],ebx        # 0x5555555581d4
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555824e     93824992248398         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555273     <Walk.Walk_Go+6>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555555581d4`. That is the place that we call `Place`. It copies 4 bytes from `ebx` into the memory at `[Place]`. The number is `1`. Before, the memory at `[Place]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555526d` and is now `0x555555555273`. The instruction is 6 bytes long (`89 1d 61 2f 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555555581d4` (`Place`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 81 of 752, line 246: `call Show_Room`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555273 <Walk.Walk_Go+6>:    call   0x5555555551b6 <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555824e     93824992248398         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x5555555551b6     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555278`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe950` and is now `0x7fffffffe948`. `rip` was `0x555555555273` and is now `0x5555555551b6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe948`, holds `78 52 55 55 55 55 00 00`. As a number that is `0x555555555278`.

#### Step 82 of 752, line 172: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <Show_Room.Show_Room_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555824e     93824992248398         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551ba     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `rsp` held `0x7fffffffe948`. The processor calculates 0x7fffffffe948 − 8 = 0x7fffffffe940 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe948` and is now `0x7fffffffe940`. `rip` was `0x5555555551b6` and is now `0x5555555551ba`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 83 of 752, line 173: `mov edi, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x5555555551ba <Show_Room.Show_Room_Push_Registers+4>:    mov    edi,DWORD PTR [rip+0x3014]        # 0x5555555581d4
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551c0     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555555581d4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `edi`. The number is `1`. Before, `edi` held `0x5555824e`. That old number is gone now. The memory at `[Place]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x55555555824e` and is now `0x1`. `rip` was `0x5555555551ba` and is now `0x5555555551c0`. The instruction is 6 bytes long (`8b 3d 14 30 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581d4` (`Place`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 84 of 752, line 174: `call Find_Room`

*get its address*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <Show_Room.Show_Room_Push_Registers+10>:    call   0x555555555160 <Find_Room.Find_Room_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x555555555160     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00005555555551c5    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Find_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe940` and is now `0x7fffffffe938`. `rip` was `0x5555555551c0` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe938`, holds `c5 51 55 55 55 55 00 00`. As a number that is `0x5555555551c5`.

#### Step 85 of 752, line 117: `mov eax, edi`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555160 <Find_Room.Find_Room_Calculate>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x555555555162     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00005555555551c5    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is `1`. Before, `eax` held `0x55558114`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558114` and is now `0x1`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 752, line 118: `imul eax, ROOM_SIZE`

*how far behind the first one?*

```text
(gdb) x/i $rip
=> 0x555555555162 <Find_Room.Find_Room_Calculate+2>:    imul   eax,eax,0x20
(gdb) stepi
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x555555555165     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00005555555551c5    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
```

- **What:** It multiplies with a sign: 1 × 32 = 32. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x20`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`6b c0 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 752, line 119: `lea rcx, [Rooms]`

*load address of the first one*

```text
(gdb) x/i $rip
=> 0x555555555165 <Find_Room.Find_Room_Calculate+5>:    lea    rcx,[rip+0x2fa8]        # 0x555555558114
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x55555555516c     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00005555555551c5    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558114` goes into `rcx`. This is the address of `Rooms`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`48 8d 0d a8 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 752, line 120: `add rax, rcx`

*add the distance*

```text
(gdb) x/i $rip
=> 0x55555555516c <Find_Room.Find_Room_Calculate+12>:    add    rax,rcx
(gdb) stepi
(gdb) info registers
* rax 0x555555558134     93824992248116         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x55555555516f     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00005555555551c5    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
```

- **What:** `rax` held 32 (in hex `0x20`). `rcx` holds `0x555555558114`. The processor calculates 32 + 0x555555558114 = 0x555555558134 and puts the result into `rax`.
- **Registers:**  `rax` was `0x20` and is now `0x555555558134`. `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`48 01 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 752, line 121: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555516f <Find_Room.Find_Room_Calculate+15>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558134     93824992248116         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551c5     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe938` and is now `0x7fffffffe940`. `rip` was `0x55555555516f` and is now `0x5555555551c5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe938`. There stood `c5 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 90 of 752, line 175: `lea rdi, [Form_Room]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Room.Show_Room_Push_Registers+15>:    lea    rdi,[rip+0x300c]        # 0x5555555581d8
(gdb) stepi
(gdb) info registers
  rax 0x555555558134     93824992248116         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x5555555581d8     93824992248280         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551cc     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555555581d8` goes into `rdi`. This is the address of `Form_Room`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555555581d8`. `rip` was `0x5555555551c5` and is now `0x5555555551cc`. The instruction is 7 bytes long (`48 8d 3d 0c 30 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 752, line 176: `mov rsi, [rax+NAME]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x5555555551cc <Show_Room.Show_Room_Push_Registers+22>:    mov    rsi,QWORD PTR [rax]
(gdb) x/8xb 0x555555558134
0x555555558134:    0x39    0x80    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558134     93824992248116         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
* rsi 0x555555558039     93824992247865         r13 0x1                1                      fs     0x0                0
  rdi 0x5555555581d8     93824992248280         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551cf     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558134
0x555555558134:    0x39    0x80    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558134`. That is the address: `0x555555558134`. That is the place that we call `Rooms+32`. It copies 8 bytes from the memory at `[rax+NAME]` into `rsi`. The number is `0x555555558039`. Before, `rsi` held `0x55555555a020`. That old number is gone now. The memory at `[rax+NAME]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x55555555a020` and is now `0x555555558039`. `rip` was `0x5555555551cc` and is now `0x5555555551cf`. The instruction is 3 bytes long (`48 8b 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558134` (`Rooms+32`): `39 80 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555558039`.

#### Step 92 of 752, line 177: `mov rdx, [rax+TEXT]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x5555555551cf <Show_Room.Show_Room_Push_Registers+25>:    mov    rdx,QWORD PTR [rax+0x8]
(gdb) x/8xb 0x55555555813c
0x55555555813c:    0x42    0x80    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558134     93824992248116         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
* rdx 0x555555558042     93824992247874         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558039     93824992247865         r13 0x1                1                      fs     0x0                0
  rdi 0x5555555581d8     93824992248280         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551d3     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x55555555813c
0x55555555813c:    0x42    0x80    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558134`. It calculates `rax+0x8` and gets `0x55555555813c`. That is the place that we call `Rooms+40`. It copies 8 bytes from the memory at `[rax+TEXT]` into `rdx`. The number is `0x555555558042`. Before, `rdx` held `0x55555555a021`. That old number is gone now. The memory at `[rax+TEXT]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x55555555a021` and is now `0x555555558042`. `rip` was `0x5555555551cf` and is now `0x5555555551d3`. The instruction is 4 bytes long (`48 8b 50 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555813c` (`Rooms+40`): `42 80 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555558042`.

#### Step 93 of 752, line 178: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551d3 <Show_Room.Show_Room_Push_Registers+29>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x202              514                    ds     0x0                0
  rdx 0x555555558042     93824992247874         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558039     93824992247865         r13 0x1                1                      fs     0x0                0
  rdi 0x5555555581d8     93824992248280         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551d5     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558134`.
- **Registers:**  `rax` was `0x555555558134` and is now `0x0`. `rip` was `0x5555555551d3` and is now `0x5555555551d5`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 752, line 179: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <Show_Room.Show_Room_Push_Registers+31>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0xffffffff         4294967295             ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
* rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe760     140737488349024        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551da     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 68 (in hex `0x44`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x44`. `rcx` was `0x555555558114` and is now `0x0`. `rdx` was `0x555555558042` and is now `0x0`. `rsi` was `0x555555558039` and is now `0x7fffffffe791`. `rdi` was `0x5555555581d8` and is now `0x7fffffffe760`. `r10` was `0x0` and is now `0xffffffff`. `r11` was `0x202` and is now `0x0`. `rip` was `0x5555555551d5` and is now `0x5555555551da`. The instruction is 5 bytes long (`e8 66 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 752, line 180: `mov edi, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x5555555551da <Show_Room.Show_Room_Push_Registers+36>:    mov    edi,DWORD PTR [rip+0x2ff4]        # 0x5555555581d4
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x7fffffffe791     140737488349073        r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551e0     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555555581d4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `edi`. The number is `1`. Before, `edi` held `0xffffe760` (with a sign that is -6304). That old number is gone now. The memory at `[Place]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe760` and is now `0x1`. `rip` was `0x5555555551da` and is now `0x5555555551e0`. The instruction is 6 bytes long (`8b 3d f4 2f 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581d4` (`Place`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 96 of 752, line 181: `lea rsi, [Form_See]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <Show_Room.Show_Room_Push_Registers+42>:    lea    rsi,[rip+0x2fff]        # 0x5555555581e6
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
* rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551e7     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555555581e6` goes into `rsi`. This is the address of `Form_See`.
- **Registers:**  `rsi` was `0x7fffffffe791` and is now `0x5555555581e6`. `rip` was `0x5555555551e0` and is now `0x5555555551e7`. The instruction is 7 bytes long (`48 8d 35 ff 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 752, line 182: `call Show_Things`

*show what lies here*

```text
(gdb) x/i $rip
=> 0x5555555551e7 <Show_Room.Show_Room_Push_Registers+49>:    call   0x555555555170 <Show_Things.Show_Things_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x555555555170     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00005555555551ec    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ec`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Things`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe940` and is now `0x7fffffffe938`. `rip` was `0x5555555551e7` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe938`, holds `ec 51 55 55 55 55 00 00`. As a number that is `0x5555555551ec`.

#### Step 98 of 752, line 134: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Show_Things.Show_Things_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555171     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe938` becomes `0x7fffffffe930`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe938` and is now `0x7fffffffe930`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe930`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 99 of 752, line 135: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555171 <Show_Things.Show_Things_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555173     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x00007fffffffeaa8    0x0000000000000001
0x7fffffffe938:    0x00005555555551ec    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe930` becomes `0x7fffffffe928`. Then the number `0x7fffffffeaa8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe930` and is now `0x7fffffffe928`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe928`, holds `a8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaa8`.

#### Step 100 of 752, line 136: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_Things.Show_Things_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe920     0x7fffffffe920       * rip    0x555555555175     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe928` becomes `0x7fffffffe920`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe928` and is now `0x7fffffffe920`. `rip` was `0x555555555173` and is now `0x555555555175`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe920`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 101 of 752, line 137: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555175 <Show_Things.Show_Things_Push_Registers+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe918     0x7fffffffe918       * rip    0x555555555177     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe918:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe928:    0x00007fffffffeaa8    0x0000000000000001
0x7fffffffe938:    0x00005555555551ec    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe920` becomes `0x7fffffffe918`. Then the number `0x7ffff7ffd000` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe920` and is now `0x7fffffffe918`. `rip` was `0x555555555175` and is now `0x555555555177`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe918`, holds `00 d0 ff f7 ff 7f 00 00`. As a number that is `0x7ffff7ffd000`.

#### Step 102 of 752, line 138: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555177 <Show_Things.Show_Things_Push_Registers+7>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555517b     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** `rsp` held `0x7fffffffe918`. The processor calculates 0x7fffffffe918 − 8 = 0x7fffffffe910 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe918` and is now `0x7fffffffe910`. `rip` was `0x555555555177` and is now `0x55555555517b`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 103 of 752, line 139: `mov r12d, edi`

*keep the place*

```text
(gdb) x/i $rip
=> 0x55555555517b <Show_Things.Show_Things_Push_Registers+11>:    mov    r12d,edi
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555517e     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** It copies 4 bytes from `edi` into `r12d`. The number is `1`. Before, `r12d` held `0xffffeaa8` (with a sign that is -5464). That old number is gone now. `edi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaa8` and is now `0x1`. `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`41 89 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 752, line 140: `mov r13, rsi`

*keep the line*

```text
(gdb) x/i $rip
=> 0x55555555517e <Show_Things.Show_Things_Push_Registers+14>:    mov    r13,rsi
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294       * r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555181     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** It copies 8 bytes from `rsi` into `r13`. The number is `0x5555555581e6`. Before, `r13` held `1`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `r13` was `0x1` and is now `0x5555555581e6`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`49 89 f5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 752, line 141: `lea rbx, [Items]`

*load address of the first thing*

```text
(gdb) x/i $rip
=> 0x555555555181 <Show_Things.Show_Things_Push_Registers+17>:    lea    rbx,[rip+0x302c]        # 0x5555555581b4
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555581b4     93824992248244         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555188     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555555581b4` goes into `rbx`. This is the address of `Items`.
- **Registers:**  `rbx` was `0x1` and is now `0x5555555581b4`. `rip` was `0x555555555181` and is now `0x555555555188`. The instruction is 7 bytes long (`48 8d 1d 2c 30 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 752, line 142: `mov r14d, ITEMS`

*load the number of things*

```text
(gdb) x/i $rip
=> 0x555555555188 <Show_Things.Show_Things_Push_Registers+24>:    mov    r14d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581b4     93824992248244         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                    * r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555518e     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** It puts the number `2` into `r14d`. That fills 4 bytes. Before, `r14d` held `0xf7ffd000`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x7ffff7ffd000` and is now `0x2`. `rip` was `0x555555555188` and is now `0x55555555518e`. The instruction is 6 bytes long (`41 be 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 752, line 144: `cmp [rbx+WHERE], r12d`

*is the thing here?*

```text
(gdb) x/i $rip
=> 0x55555555518e <Show_Things.Show_Things_Next>:    cmp    DWORD PTR [rbx+0x8],r12d
(gdb) x/4xb 0x5555555581bc
0x5555555581bc:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581b4     93824992248244         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555192     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
(gdb) x/4xb 0x5555555581bc
0x5555555581bc:    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581b4`. It calculates `rbx+0x8` and gets `0x5555555581bc`. That is the place that we call `Items+8`. `cmp` compares the memory at `[rbx+WHERE]`, which holds `2`, with `r12d`, which holds `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`44 39 63 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581bc` (`Items+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 108 of 752, line 145: `jne .Show_Things_Skip`

*no, go on*

```text
(gdb) x/i $rip
=> 0x555555555192 <Show_Things.Show_Things_Next+4>:    jne    0x5555555551a1 <Show_Things.Show_Things_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581b4     93824992248244         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x5555555551a1     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555192` and is now `0x5555555551a1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 752, line 151: `add rbx, ITEM_SIZE`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Things.Show_Things_Skip>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x5555555551a5     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** `rbx` held `0x5555555581b4`. The processor calculates 0x5555555581b4 + 16 = 0x5555555581c4 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555555581b4` and is now `0x5555555581c4`. `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 752, line 152: `dec r14d`

*one thing less*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Show_Things.Show_Things_Skip+4>:    dec    r14d
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                    * r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x5555555551a8     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** `r14d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r14` was `0x2` and is now `0x1`. `rip` was `0x5555555551a5` and is now `0x5555555551a8`. The instruction is 3 bytes long (`41 ff ce`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 752, line 153: `jnz .Show_Things_Next`

*repeat for all things*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Things.Show_Things_Skip+7>:    jne    0x55555555518e <Show_Things.Show_Things_Next>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555518e     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551a8` and is now `0x55555555518e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 752, line 144: `cmp [rbx+WHERE], r12d`

*is the thing here?*

```text
(gdb) x/i $rip
=> 0x55555555518e <Show_Things.Show_Things_Next>:    cmp    DWORD PTR [rbx+0x8],r12d
(gdb) x/4xb 0x5555555581cc
0x5555555581cc:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555192     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
(gdb) x/4xb 0x5555555581cc
0x5555555581cc:    0x03    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581c4`. It calculates `rbx+0x8` and gets `0x5555555581cc`. That is the place that we call `Items+24`. `cmp` compares the memory at `[rbx+WHERE]`, which holds `3`, with `r12d`, which holds `1`. Secretly it subtracts: 3 − 1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`44 39 63 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581cc` (`Items+24`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 113 of 752, line 145: `jne .Show_Things_Skip`

*no, go on*

```text
(gdb) x/i $rip
=> 0x555555555192 <Show_Things.Show_Things_Next+4>:    jne    0x5555555551a1 <Show_Things.Show_Things_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x5555555551a1     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555192` and is now `0x5555555551a1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 752, line 151: `add rbx, ITEM_SIZE`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Things.Show_Things_Skip>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x5555555551a5     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** `rbx` held `0x5555555581c4`. The processor calculates 0x5555555581c4 + 16 = 0x5555555581d4 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555555581c4` and is now `0x5555555581d4`. `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 752, line 152: `dec r14d`

*one thing less*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Show_Things.Show_Things_Skip+4>:    dec    r14d
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                    * r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x5555555551a8     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** `r14d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r14` was `0x1` and is now `0x0`. `rip` was `0x5555555551a5` and is now `0x5555555551a8`. The instruction is 3 bytes long (`41 ff ce`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 752, line 153: `jnz .Show_Things_Next`

*repeat for all things*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Things.Show_Things_Skip+7>:    jne    0x55555555518e <Show_Things.Show_Things_Next>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x5555555551aa     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x00007ffff7e13580    0x00007ffff7ffd000
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551a8` and is now `0x5555555551aa`. The instruction is 2 bytes long (`75 e4`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 752, line 155: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <Show_Things.Show_Things_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe918     0x7fffffffe918       * rip    0x5555555551ae     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe918:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe928:    0x00007fffffffeaa8    0x0000000000000001
0x7fffffffe938:    0x00005555555551ec    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe910`. The processor calculates 0x7fffffffe910 + 8 = 0x7fffffffe918 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe910` and is now `0x7fffffffe918`. `rip` was `0x5555555551aa` and is now `0x5555555551ae`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 118 of 752, line 156: `pop r14`

*pop r14 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Show_Things.Show_Things_Pop_Registers+4>:    pop    r14
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x1                1                    * r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe920     0x7fffffffe920       * rip    0x5555555551b0     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe920:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r14`: `0x7ffff7ffd000`. Then `rsp` becomes 8 larger: `0x7fffffffe918` becomes `0x7fffffffe920`.
- **Registers:**  `rsp` was `0x7fffffffe918` and is now `0x7fffffffe920`. `r14` was `0x0` and is now `0x7ffff7ffd000`. `rip` was `0x5555555551ae` and is now `0x5555555551b0`. The instruction is 2 bytes long (`41 5e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe918`. There stood `00 d0 ff f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 119 of 752, line 157: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <Show_Things.Show_Things_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x5555555581e6     93824992248294       * r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x5555555551b2     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x00007fffffffeaa8    0x0000000000000001
0x7fffffffe938:    0x00005555555551ec    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe920` becomes `0x7fffffffe928`.
- **Registers:**  `rsp` was `0x7fffffffe920` and is now `0x7fffffffe928`. `r13` was `0x5555555581e6` and is now `0x1`. `rip` was `0x5555555551b0` and is now `0x5555555551b2`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe920`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 120 of 752, line 158: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Things.Show_Things_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x5555555551b4     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000001    0x00005555555551ec
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaa8`. Then `rsp` becomes 8 larger: `0x7fffffffe928` becomes `0x7fffffffe930`.
- **Registers:**  `rsp` was `0x7fffffffe928` and is now `0x7fffffffe930`. `r12` was `0x1` and is now `0x7fffffffeaa8`. `rip` was `0x5555555551b2` and is now `0x5555555551b4`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe928`. There stood `a8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 121 of 752, line 159: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <Show_Things.Show_Things_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x5555555551b5     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00005555555551ec    0x0000000000000001
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe930` becomes `0x7fffffffe938`.
- **Registers:**  `rbx` was `0x5555555581d4` and is now `0x1`. `rsp` was `0x7fffffffe930` and is now `0x7fffffffe938`. `rip` was `0x5555555551b4` and is now `0x5555555551b5`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe930`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 122 of 752, line 160: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Things.Show_Things_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551ec     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000555555555278
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ec`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe938` and is now `0x7fffffffe940`. `rip` was `0x5555555551b5` and is now `0x5555555551ec`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe938`. There stood `ec 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 123 of 752, line 184: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ec <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x5555555551f0     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000555555555278    0x0000000000000000
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** `rsp` held `0x7fffffffe940`. The processor calculates 0x7fffffffe940 + 8 = 0x7fffffffe948 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe940` and is now `0x7fffffffe948`. `rip` was `0x5555555551ec` and is now `0x5555555551f0`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 124 of 752, line 185: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551f0 <Show_Room.Show_Room_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555278     <Walk.Walk_Go+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555278`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe948` and is now `0x7fffffffe950`. `rip` was `0x5555555551f0` and is now `0x555555555278`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe948`. There stood `78 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 125 of 752, line 247: `jmp .Walk_Pop_Registers`

*done*

```text
(gdb) x/i $rip
=> 0x555555555278 <Walk.Walk_Go+11>:    jmp    0x55555555527f <Walk.Walk_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555527f     <Walk.Walk_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555552da
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** This jump asks nothing. It always goes to `.Walk_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555278` and is now `0x55555555527f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 752, line 251: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555527f <Walk.Walk_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555280     <Walk.Walk_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555552da    0x00007fffffffea20
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe950` becomes `0x7fffffffe958`.
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rsp` was `0x7fffffffe950` and is now `0x7fffffffe958`. `rip` was `0x55555555527f` and is now `0x555555555280`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe950`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 127 of 752, line 252: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555280 <Walk.Walk_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555552da     <Obey.Obey_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555552da`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe960`. `rip` was `0x555555555280` and is now `0x5555555552da`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe958`. There stood `da 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 128 of 752, line 294: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555552da <Obey.Obey_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe968     0x7fffffffe968       * rip    0x5555555552de     <Obey.Obey_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
0x7fffffffe998:    0x00005555555552df    0x00007fffffffe9e0
```

- **What:** `rsp` held `0x7fffffffe960`. The processor calculates 0x7fffffffe960 + 8 = 0x7fffffffe968 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe960` and is now `0x7fffffffe968`. `rip` was `0x5555555552da` and is now `0x5555555552de`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 129 of 752, line 295: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555552de <Obey.Obey_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555530a     <main.main_Next+22>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555530a`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe968` and is now `0x7fffffffe970`. `rip` was `0x5555555552de` and is now `0x55555555530a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe968`. There stood `0a 53 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 130 of 752, line 319: `cmp dword [Place], GOAL`

*is the player in the last room?*

```text
(gdb) x/i $rip
=> 0x55555555530a <main.main_Next+22>:    cmp    DWORD PTR [rip+0x2ec3],0x4        # 0x5555555581d4
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555311     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555555581d4`. That is the place that we call `Place`. `cmp` compares the memory at `[Place]`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555530a` and is now `0x555555555311`. The instruction is 7 bytes long (`83 3d c3 2e 00 00 04`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581d4` (`Place`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 131 of 752, line 320: `jne .main_Next`

*no, go on*

```text
(gdb) x/i $rip
=> 0x555555555311 <main.main_Next+29>:    jne    0x5555555552f4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552f4     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555311` and is now `0x5555555552f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 752, line 312: `call getchar wrt ..plt`

*read one letter*

```text
(gdb) x/i $rip
=> 0x5555555552f4 <main.main_Next>:    call   0x555555555050 <getchar@plt>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552f9     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `getchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x44` and is now `0xa`. `rdx` was `0x0` and is now `0x55555555a022`. `rip` was `0x5555555552f4` and is now `0x5555555552f9`. The instruction is 5 bytes long (`e8 57 fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 752, line 313: `cmp eax, 'q'`

*quit?*

```text
(gdb) x/i $rip
=> 0x5555555552f9 <main.main_Next+5>:    cmp    eax,0x71
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552fc     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 113 (in hex `0x71`). Secretly it subtracts: 10 − 113 = -103. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555552f9` and is now `0x5555555552fc`. The instruction is 3 bytes long (`83 f8 71`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 752, line 314: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x5555555552fc <main.main_Next+8>:    je     0x55555555531f <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552fe     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555552fc` and is now `0x5555555552fe`. The instruction is 2 bytes long (`74 21`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 752, line 315: `cmp eax, -1`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x5555555552fe <main.main_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555301     <main.main_Next+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number `0xffffffff`. Secretly it subtracts: 10 − -1 = 11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555552fe` and is now `0x555555555301`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 752, line 316: `je .main_Pop_Registers`

*branch if there is none*

```text
(gdb) x/i $rip
=> 0x555555555301 <main.main_Next+13>:    je     0x55555555531f <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555303     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555301` and is now `0x555555555303`. The instruction is 2 bytes long (`74 1c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 752, line 317: `mov edi, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555303 <main.main_Next+15>:    mov    edi,eax
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555305     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It copies 4 bytes from `eax` into `edi`. The number is 10 (in hex `0xa`). Before, `edi` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0xa`. `rip` was `0x555555555303` and is now `0x555555555305`. The instruction is 2 bytes long (`89 c7`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 752, line 318: `call Obey`

*do it*

```text
(gdb) x/i $rip
=> 0x555555555305 <main.main_Next+17>:    call   0x555555555281 <Obey.Obey_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe968     0x7fffffffe968       * rip    0x555555555281     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
0x7fffffffe998:    0x00005555555552df    0x00007fffffffe9e0
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555530a`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Obey`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe970` and is now `0x7fffffffe968`. `rip` was `0x555555555305` and is now `0x555555555281`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe968`, holds `0a 53 55 55 55 55 00 00`. As a number that is `0x55555555530a`.

#### Step 139 of 752, line 264: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555281 <Obey.Obey_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555285     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `rsp` held `0x7fffffffe968`. The processor calculates 0x7fffffffe968 − 8 = 0x7fffffffe960 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe968` and is now `0x7fffffffe960`. `rip` was `0x555555555281` and is now `0x555555555285`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 140 of 752, line 265: `mov eax, edi`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555285 <Obey.Obey_Push_Registers+4>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555287     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is 10 (in hex `0xa`). The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555285` and is now `0x555555555287`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 752, line 266: `cmp eax, 't'`

*take?*

```text
(gdb) x/i $rip
=> 0x555555555287 <Obey.Obey_Push_Registers+6>:    cmp    eax,0x74
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x55555555528a     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 116 (in hex `0x74`). Secretly it subtracts: 10 − 116 = -106. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555287` and is now `0x55555555528a`. The instruction is 3 bytes long (`83 f8 74`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 752, line 267: `je .Obey_Take`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x55555555528a <Obey.Obey_Push_Registers+9>:    je     0x5555555552bb <Obey.Obey_Take>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x55555555528c     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555528a` and is now `0x55555555528c`. The instruction is 2 bytes long (`74 2f`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 752, line 268: `cmp eax, 'b'`

*bag?*

```text
(gdb) x/i $rip
=> 0x55555555528c <Obey.Obey_Push_Registers+11>:    cmp    eax,0x62
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x55555555528f     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 98 (in hex `0x62`). Secretly it subtracts: 10 − 98 = -88. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555528c` and is now `0x55555555528f`. The instruction is 3 bytes long (`83 f8 62`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 752, line 269: `je .Obey_Bag`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x55555555528f <Obey.Obey_Push_Registers+14>:    je     0x5555555552c2 <Obey.Obey_Bag>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555291     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555528f` and is now `0x555555555291`. The instruction is 2 bytes long (`74 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 752, line 270: `mov edi, 0`

*way to the north*

```text
(gdb) x/i $rip
=> 0x555555555291 <Obey.Obey_Push_Registers+16>:    mov    edi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555296     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It puts the number `0` into `edi`. That fills 4 bytes. Before, `edi` held 10 (in hex `0xa`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0xa` and is now `0x0`. `rip` was `0x555555555291` and is now `0x555555555296`. The instruction is 5 bytes long (`bf 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 752, line 271: `cmp eax, 'n'`

*north?*

```text
(gdb) x/i $rip
=> 0x555555555296 <Obey.Obey_Push_Registers+21>:    cmp    eax,0x6e
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555299     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 110 (in hex `0x6e`). Secretly it subtracts: 10 − 110 = -100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555296` and is now `0x555555555299`. The instruction is 3 bytes long (`83 f8 6e`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 752, line 272: `je .Obey_Walk`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555555299 <Obey.Obey_Push_Registers+24>:    je     0x5555555552d5 <Obey.Obey_Walk>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x55555555529b     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555299` and is now `0x55555555529b`. The instruction is 2 bytes long (`74 3a`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 752, line 273: `mov edi, 1`

*way to the south*

```text
(gdb) x/i $rip
=> 0x55555555529b <Obey.Obey_Push_Registers+26>:    mov    edi,0x1
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555552a0     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It puts the number `1` into `edi`. That fills 4 bytes. Before, `edi` held `0`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x0` and is now `0x1`. `rip` was `0x55555555529b` and is now `0x5555555552a0`. The instruction is 5 bytes long (`bf 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 752, line 274: `cmp eax, 's'`

*south?*

```text
(gdb) x/i $rip
=> 0x5555555552a0 <Obey.Obey_Push_Registers+31>:    cmp    eax,0x73
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555552a3     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 115 (in hex `0x73`). Secretly it subtracts: 10 − 115 = -105. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555552a0` and is now `0x5555555552a3`. The instruction is 3 bytes long (`83 f8 73`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 752, line 275: `je .Obey_Walk`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x5555555552a3 <Obey.Obey_Push_Registers+34>:    je     0x5555555552d5 <Obey.Obey_Walk>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555552a5     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555552a3` and is now `0x5555555552a5`. The instruction is 2 bytes long (`74 30`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 61 to 150 of the 752 steps of `adventure`.** You find all of them in the extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf).

---

## More Programs

The extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf) shows the steps of the other programs of this chapter, too: `drop` (1001), `larger` (645), `locks` (995).

[Back to Week 46](WEEK046.md)
