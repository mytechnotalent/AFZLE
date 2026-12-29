;
; FILE: press.asm
;
; DESCRIPTION:
; Two ways to ask for a key.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern IsKeyDown                                                ; asks if a key is held down
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
GOLD                          equ 0xFF32BEFA                    ; warm yellow
SPACE                         equ 32                            ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Press", 0                                          ; title of the window
Held:
  dd        0                                                   ; pictures with the key down
Pressed:
  dd        0                                                   ; how often it was pressed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the space bar in two ways.
;
; @details The upper row counts pictures, the lower one counts presses.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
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
  mov       edi, SPACE                                          ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held down?
  movzx     eax, al                                             ; 0 or 1
  add       [Held], eax                                         ; count the picture
  mov       edi, SPACE                                          ; load the key
  call      IsKeyPressed wrt ..plt                              ; was it just pressed?
  movzx     eax, al                                             ; 0 or 1
  add       [Pressed], eax                                      ; count the press
  xor       ebx, ebx                                            ; begin with mark 0
.main_Upper:
  cmp       ebx, [Held]                                         ; compare with the counter
  jge       .main_Upper_Done                                    ; all are drawn
  imul      edi, ebx, 12                                        ; 12 pixels for each mark
  add       edi, 40                                             ; the first one begins here
  mov       esi, 100                                            ; load the row
  mov       edx, 8                                              ; load the width
  mov       ecx, 60                                             ; load the height
  mov       r8d, GOLD                                           ; load the color
  call      DrawRectangle wrt ..plt                             ; draw one mark
  inc       ebx                                                 ; go to the next one
  jmp       .main_Upper                                         ; repeat
.main_Upper_Done:
  xor       ebx, ebx                                            ; begin with mark 0
.main_Lower:
  cmp       ebx, [Pressed]                                      ; compare with the counter
  jge       .main_Lower_Done                                    ; all are drawn
  imul      edi, ebx, 12                                        ; 12 pixels for each mark
  add       edi, 40                                             ; the first one begins here
  mov       esi, 220                                            ; load the row
  mov       edx, 8                                              ; load the width
  mov       ecx, 60                                             ; load the height
  mov       r8d, GREEN                                          ; load the color
  call      DrawRectangle wrt ..plt                             ; draw one mark
  inc       ebx                                                 ; go to the next one
  jmp       .main_Lower                                         ; repeat
.main_Lower_Done:
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
