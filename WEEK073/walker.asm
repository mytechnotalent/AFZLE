;
; FILE: walker.asm
;
; DESCRIPTION:
; Solution: a player that turns and walks.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern DrawLine                                                 ; draws a line
extern DrawRectangle                                            ; draws a filled box
extern IsKeyDown                                                ; asks if a key is held down
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Circle", 0                                         ; title of the window
Walk_X:
  dd        320.0                                               ; place, across
Walk_Y:
  dd        200.0                                               ; place, down
Angle:
  dd        90.0                                                ; it looks to the top
Turn_Speed:
  dd        120.0                                               ; degrees in one second
Walk_Speed:
  dd        100.0                                               ; pixels in one second
Nose:
  dd        25.0                                                ; length of the line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks with the arrow keys.
;
; @details The angle says how a step is split into X and Y.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       edi, KEY_LEFT                                       ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Angle]                                       ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Angle], xmm1                                       ; store it
.main_Right:
  mov       edi, KEY_RIGHT                                      ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Walk                                          ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Angle]                                       ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Angle], xmm1                                       ; store it
.main_Walk:
  mov       edi, KEY_UP                                         ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Draw                                          ; branch if it is
  movss     xmm0, [Angle]                                       ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Walk_Speed]                                  ; pixels in one second
  mulss     xmm0, [Step]                                        ; pixels in this picture
  addss     xmm0, [Walk_X]                                      ; add the old place
  movss     [Walk_X], xmm0                                      ; store it
  movss     xmm0, [Angle]                                       ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Walk_Speed]                                  ; pixels in one second
  mulss     xmm0, [Step]                                        ; pixels in this picture
  movss     xmm1, [Walk_Y]                                      ; load the old place
  subss     xmm1, xmm0                                          ; the screen counts down
  movss     [Walk_Y], xmm1                                      ; store it
.main_Draw:
  cvtss2si  ebx, [Walk_X]                                       ; X as a whole number
  cvtss2si  r12d, [Walk_Y]                                      ; Y as a whole number
  mov       r8d, GREEN                                          ; load the color
  lea       edi, [rbx-8]                                        ; its left edge
  lea       esi, [r12-8]                                        ; its top edge
  mov       edx, 16                                             ; load the width
  mov       ecx, 16                                             ; load the height
  call      DrawRectangle wrt ..plt                             ; draw the player
  movss     xmm0, [Angle]                                       ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Nose]                                        ; as long as the line
  addss     xmm0, [Walk_X]                                      ; from the player
  cvtss2si  r13d, xmm0                                          ; X of the end
  movss     xmm0, [Angle]                                       ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Nose]                                        ; as long as the line
  movss     xmm1, [Walk_Y]                                      ; load the player
  subss     xmm1, xmm0                                          ; the screen counts down
  mov       r8d, WHITE                                          ; load the color
  cvtss2si  ecx, xmm1                                           ; Y of the end
  mov       edi, ebx                                            ; load X of the player
  mov       esi, r12d                                           ; load Y of the player
  mov       edx, r13d                                           ; load X of the end
  call      DrawLine wrt ..plt                                  ; draw where it looks
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
