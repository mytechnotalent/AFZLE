;
; FILE: hunter.asm
;
; DESCRIPTION:
; Solution: a hunter that is equally fast in every direction.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern IsKeyDown                                                ; asks if a key is held down
extern Length                                                   ; measures the length of an arrow
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_DOWN                      equ 264                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Hunter", 0                                         ; title of the window
Hero_X:
  dd        500.0                                               ; place of the player, across
Hero_Y:
  dd        300.0                                               ; place of the player, down
Hunter_X:
  dd        60.0                                                ; place of the hunter, across
Hunter_Y:
  dd        60.0                                                ; place of the hunter, down
Pace:
  dd        2.0                                                 ; way of the player in one picture
Speed:
  dd        90.0                                                ; way of the hunter in one second
Touch:
  dd        14.0                                                ; so near it has caught the player

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Way_X:
  resd      1                                                   ; way to the player, across
Way_Y:
  resd      1                                                   ; way to the player, down

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Follows the player over the shortest way.
;
; @details The arrow to the player gets the length of one step.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       edi, KEY_RIGHT                                      ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Left                                          ; branch if it is
  movss     xmm0, [Hero_X]                                      ; load the place
  addss     xmm0, [Pace]                                        ; go right
  movss     [Hero_X], xmm0                                      ; store it
.main_Left:
  mov       edi, KEY_LEFT                                       ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Up                                            ; branch if it is
  movss     xmm0, [Hero_X]                                      ; load the place
  subss     xmm0, [Pace]                                        ; go left
  movss     [Hero_X], xmm0                                      ; store it
.main_Up:
  mov       edi, KEY_UP                                         ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Down                                          ; branch if it is
  movss     xmm0, [Hero_Y]                                      ; load the place
  subss     xmm0, [Pace]                                        ; go up
  movss     [Hero_Y], xmm0                                      ; store it
.main_Down:
  mov       edi, KEY_DOWN                                       ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Hunt                                          ; branch if it is
  movss     xmm0, [Hero_Y]                                      ; load the place
  addss     xmm0, [Pace]                                        ; go down
  movss     [Hero_Y], xmm0                                      ; store it
.main_Hunt:
  movss     xmm0, [Hero_X]                                      ; load the player, across
  subss     xmm0, [Hunter_X]                                    ; way from the hunter
  movss     [Way_X], xmm0                                       ; keep it
  movss     xmm1, [Hero_Y]                                      ; load the player, down
  subss     xmm1, [Hunter_Y]                                    ; way from the hunter
  movss     [Way_Y], xmm1                                       ; keep it
  call      Length                                              ; how far is it?
  comiss    xmm0, [Touch]                                       ; is it there?
  jbe       .main_Draw                                          ; branch if it is
  movss     xmm2, [Speed]                                       ; pixels in one second
  mulss     xmm2, [Step]                                        ; pixels in this picture
  divss     xmm2, xmm0                                          ; which part of the way is that?
  movss     xmm0, [Way_X]                                       ; load the way, across
  mulss     xmm0, xmm2                                          ; only this part of it
  addss     xmm0, [Hunter_X]                                    ; add the old place
  movss     [Hunter_X], xmm0                                    ; store it
  movss     xmm0, [Way_Y]                                       ; load the way, down
  mulss     xmm0, xmm2                                          ; only this part of it
  addss     xmm0, [Hunter_Y]                                    ; add the old place
  movss     [Hunter_Y], xmm0                                    ; store it
.main_Draw:
  cvtss2si  eax, [Hero_X]                                       ; X as a whole number
  cvtss2si  r10d, [Hero_Y]                                      ; Y as a whole number
  lea       edi, [rax-8]                                        ; its left edge
  lea       esi, [r10-8]                                        ; its top edge
  mov       edx, 16                                             ; load the width
  mov       ecx, 16                                             ; load the height
  mov       r8d, GREEN                                          ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the player
  cvtss2si  eax, [Hunter_X]                                     ; X as a whole number
  cvtss2si  r10d, [Hunter_Y]                                    ; Y as a whole number
  lea       edi, [rax-8]                                        ; its left edge
  lea       esi, [r10-8]                                        ; its top edge
  mov       edx, 16                                             ; load the width
  mov       ecx, 16                                             ; load the height
  mov       r8d, RED                                            ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the hunter
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
