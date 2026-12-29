;
; FILE: flag.asm
;
; DESCRIPTION:
; Solution: a flag with three stripes.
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
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
BLUE                          equ 0xFFE66E28                    ; strong blue
WHITE                         equ 0xFFEEF0EB                    ; nearly white
RED                           equ 0xFF3C28E6                    ; warning red

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Flag", 0                                           ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws three stripes one below the other.
;
; @details Each one has a third of the height.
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
  mov       edi, 140                                            ; left edge
  mov       esi, 80                                             ; top edge
  mov       edx, 360                                            ; width
  mov       ecx, 80                                             ; height
  mov       r8d, BLUE                                           ; first stripe
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 140                                            ; left edge
  mov       esi, 160                                            ; top edge
  mov       edx, 360                                            ; width
  mov       ecx, 80                                             ; height
  mov       r8d, WHITE                                          ; second stripe
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 140                                            ; left edge
  mov       esi, 240                                            ; top edge
  mov       edx, 360                                            ; width
  mov       ecx, 80                                             ; height
  mov       r8d, RED                                            ; third stripe
  call      DrawRectangle wrt ..plt                             ; draw the box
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
