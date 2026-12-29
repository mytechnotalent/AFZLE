;
; FILE: house.asm
;
; DESCRIPTION:
; Draws a house out of simple shapes.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawCircle                                               ; draws a filled circle
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
RED                           equ 0xFF3C28E6                    ; warning red
GOLD                          equ 0xFF32BEFA                    ; warm yellow
GRAY                          equ 0xFF5A5446                    ; dark gray
WHITE                         equ 0xFFEEF0EB                    ; nearly white

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "House", 0                                          ; title of the window
Radius:
  dd        34.0                                                ; from the center to the edge

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a wall, a door, a window, the moon and the ground.
;
; @details What is drawn later covers what was drawn before.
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
  mov       edi, 0                                              ; left edge
  mov       esi, 320                                            ; top edge
  mov       edx, 640                                            ; width
  mov       ecx, 80                                             ; height
  mov       r8d, GRAY                                           ; the ground
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 220                                            ; left edge
  mov       esi, 180                                            ; top edge
  mov       edx, 200                                            ; width
  mov       ecx, 140                                            ; height
  mov       r8d, RED                                            ; the wall
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 250                                            ; left edge
  mov       esi, 240                                            ; top edge
  mov       edx, 50                                             ; width
  mov       ecx, 80                                             ; height
  mov       r8d, NIGHT                                          ; the door
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 340                                            ; left edge
  mov       esi, 210                                            ; top edge
  mov       edx, 50                                             ; width
  mov       ecx, 40                                             ; height
  mov       r8d, GOLD                                           ; the window
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 540                                            ; column of the center
  mov       esi, 80                                             ; row of the center
  movss     xmm0, [Radius]                                      ; the first float
  mov       edx, WHITE                                          ; the third whole number
  call      DrawCircle wrt ..plt                                ; draw the moon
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
