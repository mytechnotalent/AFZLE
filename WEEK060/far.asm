;
; FILE: far.asm
;
; DESCRIPTION:
; Solution: the straight way between two points.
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
Player:
  dd        1.0, 2.0                                            ; place of the player
Enemy:
  dd        4.0, 6.0                                            ; place of the enemy
Text:
  db        "%.2f", 10, 0                                       ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Measures the straight way between two points.
;
; @details The root of the sum of both squares.
;
; @param   rdi  address of the first point
; @param   rsi  address of the second point
; @retval  xmm0  the distance
;
Distance:
.Distance_Calculate:
  movss     xmm0, [rsi]                                         ; load x of the second point
  subss     xmm0, [rdi]                                         ; how far to the side?
  mulss     xmm0, xmm0                                          ; its square
  movss     xmm1, [rsi+4]                                       ; load y of the second point
  subss     xmm1, [rdi+4]                                       ; how far up or down?
  mulss     xmm1, xmm1                                          ; its square
  addss     xmm0, xmm1                                          ; add both squares
  sqrtss    xmm0, xmm0                                          ; the root is the distance
  ret                                                           ; return to caller

;
; @brief   Measures with the rule of Pythagoras.
;
; @details 3 to the side and 4 up make 5 through the air.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Player]                                       ; load address of the first point
  lea       rsi, [Enemy]                                        ; load address of the second point
  call      Distance                                            ; measure
.main_Show:
  cvtss2sd  xmm0, xmm0                                          ; make it a number with 64 bits
  lea       rdi, [Text]                                         ; load address of the line
  mov       eax, 1                                              ; 1 number with a point follows
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
