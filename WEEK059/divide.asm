;
; FILE: divide.asm
;
; DESCRIPTION:
; Calculates with numbers that have a point.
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
Width:
  dd        7.5                                                 ; width of a room
Height:
  dd        2.0                                                 ; height of a room
Text:
  db        "%.2f times %.2f is %.2f", 10, 0                    ; first line
Text_Root:
  db        "the root of %.2f is %.4f", 10, 0                   ; second line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Area:
  resd      1                                                   ; the product
Root:
  resd      1                                                   ; the square root

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies and calculates a square root.
;
; @details printf only takes numbers with 64 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  movss     xmm0, [Width]                                       ; load the first number
  mulss     xmm0, [Height]                                      ; multiply by the second one
  movss     [Area], xmm0                                        ; keep the product
  cvtss2sd  xmm0, [Width]                                       ; load the width
  cvtss2sd  xmm1, [Height]                                      ; load the height
  cvtss2sd  xmm2, [Area]                                        ; load the product
  lea       rdi, [Text]                                         ; load address of the line
  mov       eax, 3                                              ; 3 numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  sqrtss    xmm0, [Area]                                        ; calculate the square root
  movss     [Root], xmm0                                        ; keep it
  cvtss2sd  xmm0, [Area]                                        ; load the product
  cvtss2sd  xmm1, [Root]                                        ; load the root
  lea       rdi, [Text_Root]                                    ; load address of the line
  mov       eax, 2                                              ; 2 numbers with a point follow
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
