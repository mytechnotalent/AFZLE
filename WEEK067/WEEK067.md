# Week 67: A Window with raylib: Colors, Layers and Pictures from Data

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Open a window of your own
- Say what happens sixty times per second
- Mix any color out of three bytes
- Draw a picture from a list in memory

This week belongs to **Chapter 47: A window with raylib** of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf). It is the second half of the chapter.

## Review from Week 66

Last week was about *A Window with raylib: Frames, Pixels and Coordinates*. You should be able to explain these sentences in your own words:

- A game draws a new picture again and again
- x grows to the right, y grows down
- Begin, draw, end belongs in every round
- The library does the talking with Linux

---

## Part 1: Colors

Your eye has three kinds of cells for colors: for red, for green and for blue. A pixel of the screen has three tiny lamps, one for each kind. Each lamp gets a byte: 0 is off, 255 is full light. If all three shine, you see white.

![colors](colors.png)

*Each lamp from 0 to 255, and all three together.*

A color of raylib is a struct with four bytes, in this order: red, green, blue and alpha. Alpha says how much of the background is covered. 255 covers everything. In one dword that is:

![Figure](img/WEEK067-FIG01.svg)

*A color in a dword. Red is the lowest byte, because it comes first in memory.*

So `0xFF0000FF` is pure **red**, and `0xFFFF0000` is pure **blue**. Many people get this wrong the first time. With shifts from chapter 21 you can mix colors while the program runs:

**`WEEK067/colors.asm`**

```nasm
.main_Column:
  mov       r12d, ebx                                           ; red is the lowest byte
  call      Draw_Band                                           ; band 0
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 8                                             ; green is byte 1
  call      Draw_Band                                           ; band 1
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 16                                            ; blue is byte 2
  call      Draw_Band                                           ; band 2
  imul      r12d, ebx, 0x010101                                 ; the same in all three bytes
  call      Draw_Band                                           ; band 3
  xor       r13d, r13d                                          ; back to the first band
  inc       ebx                                                 ; a little brighter
  cmp       ebx, 256                                            ; compare with the count
  jl        .main_Column                                        ; repeat for all
```

---

## Part 2: Later covers earlier

![house](house.png)

*The door and the window were drawn after the wall.*

The graphics card doesn’t know what a house is. It paints pixels. If two shapes lie at the same place, the last one wins. So draw from the back to the front: first the ground, then the wall, then the door. This is why we sorted things by their distance in chapter 42.

The moon is a circle, and `DrawCircle` wants its radius as a **float**:

**`WEEK067/house.asm`**

```nasm
  mov       edi, 540                                            ; column of the center
  mov       esi, 80                                             ; row of the center
  movss     xmm0, [Radius]                                      ; the first float
  mov       edx, WHITE                                          ; the third whole number
  call      DrawCircle wrt ..plt                                ; draw the moon
```

Look at the places. Floats are counted alone, so the radius is in `xmm0`. The color is the third **whole** number, so it is in `edx`.

---

## Part 3: Loops that draw

A chessboard has 64 fields. Nobody writes 64 calls. Two loops are enough, one for the rows and one for the columns, and the question “is row plus column odd?” decides the color:

**`WEEK067/board.asm`**

```nasm
.main_Column:
  mov       eax, GRAY                                           ; expect a dark field
  lea       r10d, [rbx+r12]                                     ; row plus column
  test      r10d, 1                                             ; is it odd?
  jnz       .main_Draw                                          ; yes, it is dark
  mov       eax, WHITE                                          ; no, it is bright
.main_Draw:
  mov       r8d, eax                                            ; load the color
  imul      edi, r12d, SIZE                                     ; column in pixels
  add       edi, 144                                            ; the board begins here
  imul      esi, ebx, SIZE                                      ; row in pixels
  add       esi, 24                                             ; the board begins here
  mov       edx, SIZE                                           ; load the width
  mov       ecx, SIZE                                           ; load the height
  call      DrawRectangle wrt ..plt                             ; draw one field
```

![board](board.png)

![robot](robot.png)

*A picture from two loops, and a picture from a list.*

---

## Part 4: The picture is data

The robot on the right has nine boxes. They stand in a list of structs, and a small loop draws whatever is in the list:

**`WEEK067/robot.asm`**

```nasm
Boxes:
  dd        270, 60, 100, 20, GREEN                             ; the head
  dd        250, 80, 140, 80, GREEN                             ; the face
  dd        275, 105, 25, 20, NIGHT                             ; left eye
  dd        340, 105, 25, 20, NIGHT                             ; right eye
  dd        280, 140, 80, 8, NIGHT                              ; the mouth
  dd        230, 170, 180, 110, GRAY                            ; the body
  dd        295, 200, 50, 50, RED                               ; the light
  dd        250, 290, 40, 60, GRAY                              ; left leg
  dd        350, 290, 40, 60, GRAY                              ; right leg
Boxes_End:
```

**`WEEK067/robot.asm`**

```nasm
Draw_Box:
.Draw_Box_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rax, rdi                                            ; keep the address
  mov       edi, [rax+Box.left]                                 ; load the left edge
  mov       esi, [rax+Box.top]                                  ; load the top edge
  mov       edx, [rax+Box.width]                                ; load the width
  mov       ecx, [rax+Box.height]                               ; load the height
  mov       r8d, [rax+Box.color]                                ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the box
.Draw_Box_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller
```

Do you want a dog in place of the robot? Change the list. **The code stays as it is.** This is the most important idea of game engines. In FighterVex the engine knows nothing about a single level. All levels are data that you draw in an editor.

---

## Part 5: The code of this lesson

**`WEEK067/window.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My first window", 0                                ; title of the window
Text:
  db        "Hello, window", 0                                  ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a window until somebody closes it.
;
; @details Each round of the loop draws one picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, WIDTH                                          ; load the width
  mov       esi, HEIGHT                                         ; load the height
  lea       rdx, [Title]                                        ; load address of the title
  call      InitWindow wrt ..plt                                ; open the window
  mov       edi, 60                                             ; 60 pictures per second
  call      SetTargetFPS wrt ..plt                              ; wait after each picture
.main_Next:
  call      WindowShouldClose wrt ..plt                         ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing wrt ..plt                              ; begin a new picture
  mov       edi, NIGHT                                          ; load the color
  call      ClearBackground wrt ..plt                           ; fill the window
  lea       rdi, [Text]                                         ; load address of the text
  mov       esi, 180                                            ; column
  mov       edx, 180                                            ; row
  mov       ecx, 40                                             ; size of the letters
  mov       r8d, GREEN                                          ; color
  call      DrawText wrt ..plt                                  ; draw the text
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Change the color, the size and the place of the text.
> 2. Take out the call of `ClearBackground` in `colors` for a moment. Can you see a difference? Why not?
> 3. Give the robot a hat and two arms.

---

## Part 6: Common mistakes

- **`undefined reference to InitWindow`.** You have forgotten `-lraylib`, or `lib` isn’t at the right place.
- **`EndDrawing` is missing in a branch.** The window doesn’t react any more, because the keys are read there.
- **The color is invisible.** Alpha is 0. The dword must begin with `0xFF`.
- **Red and blue are swapped.** Red is the lowest byte.
- **The radius is written into `edx`.** Floats go into the xmm registers.

See every line of the programs of this chapter at work in [WEEK067a.md](WEEK067a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Mix on paper

Write as a dword with full alpha: white, black, yellow (red and green), a dark gray with 64 for each lamp. Which color is `0xFFFF00FF`?

### 2. Where does it lie?

A box has left 100, top 50, width 200 and height 80. Which is the last column that belongs to it, and which is the last row? Where must a box with a width of 200 begin so that it stands in the middle of 640 pixels?

### 3. What comes first?

You draw a night with these things: a tree, the sky, a moon, a hill, an owl in the tree. In which order do you draw them?

### 4. Fill the gaps

This is the call for the green box in the middle.

```nasm
mov       edi, 270                  ; left edge
mov       esi, 150                  ; top edge
mov       edx, _____                ; width
mov       ecx, 100                  ; height
mov       r8d, _____                ; color
call      _____ wrt ..plt           ; draw the box
```

### 5. Be the repair shop

The box should be blue, but it is red. In the program stands `BLUE equ 0xFF0000FF`. What is wrong, and what is the right number?

### 6. A flag

Draw a flag with three stripes below each other in `flag.asm`. Each stripe is 360 pixels wide and 80 high, and the flag begins at (140, 80). Then draw the flag of a country that you like.

### 7. Stairs

Draw eight steps with a loop in `stairs.asm`. Each one is 35 pixels higher than the one before. All of them stand on the ground at row 360. Hint: the top edge is the ground minus the height.

### 8. A target

Draw a target with five rings in `target.asm`, red and white in turns. Which circle must come first?

### 9. For the game

Every shooter shows the health of the player. Write `hud.asm`: the word HEALTH, a gray bar with 300 pixels, and on top of it a bar with 3 pixels for each point. Below 40 points it must be red. Such things on the screen are called *HUD*, *head-up display*. Try the values 100, 39 and 0.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. What is a frame?
2. Why is the whole picture drawn again each time?
3. What is double buffering good for?
4. Where is the place (0, 0)?
5. Which byte of a color is the lowest one?
6. Why are the boxes of the robot in a list?
7. *Chapter 27:* Where does the fifth parameter of a function go?
8. *Chapter 43:* Where does a float as a parameter go?
9. *Chapter 46:* What does the linker do with `-lraylib`?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK067`. Open the terminal, and go there:

```bash
$ cd ~/AFZLE/WEEK067
```

| Program | What it does |
| --- | --- |
| [board.asm](board.asm) | Draws a chessboard with two loops. |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [colors.asm](colors.asm) | Mixes colors out of red, green and blue. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [flag.asm](flag.asm) | Solution: a flag with three stripes. *(solution of an exercise)* |
| [house.asm](house.asm) | Draws a house out of simple shapes. |
| [hud.asm](hud.asm) | Solution: a bar that shows the health. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. |
| [robot.asm](robot.asm) | Draws a picture from a list of boxes. |
| [stairs.asm](stairs.asm) | Solution: stairs with eight steps. *(solution of an exercise)* |
| [target.asm](target.asm) | Solution: a target with five rings. *(solution of an exercise)* |
| [window.asm](window.asm) | Opens a window and writes a text into it. |

A program with a window needs the library raylib, too:

```bash
$ nasm -f elf64 board.asm
$ gcc board.o -o board -L../lib -lraylib -lGL -lX11 -lm
$ ./board
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK067a.md](WEEK067a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [47-window.pdf](../textbook/steps/47-window.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A color has four bytes: red, green, blue, alpha.
2. What is drawn later covers what was there.
3. A loop can draw a pattern.
4. A picture is a list of numbers.

---

## Glossary

|                      |                                                       |
| -------------------- | ----------------------------------------------------- |
| **pixel**            | One point of the screen.                              |
| **frame**            | One complete picture of a game.                       |
| **double buffering** | One picture is shown while the next one is drawn.     |
| **alpha**            | The part of a color that says how much it covers.     |
| **raylib**           | A free library for windows, pictures, sound and keys. |

---

## Additional Resources

- [Slides of this week](WEEK067-SLIDES.pdf)
- [Every step in GDB](WEEK067a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/47-window.pdf)
- [FREE book: Assembler from Zero (Linux Edition)](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 66](../WEEK066/WEEK066.md) | [All weeks](../README.md#syllabus) | [Week 68](../WEEK068/WEEK068.md)
