;
; FILE: cube.asm
;
; DESCRIPTION:
; Solution: a number times itself, three times.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by itself two times.
;
; @details It touches no other register.
;
; @param   edi  the number
; @retval  eax  the product
;
Cube:
.Cube_Calculate:
  mov       eax, edi                                            ; copy the number
  imul      eax, edi                                            ; the square
  imul      eax, edi                                            ; the cube
  ret                                                           ; return to caller

;
; @brief   Calculates 5 times 5 times 5.
;
; @details The result goes straight to Linux.
;
; @param   None
; @retval  eax  the number 125
;
main:
.main_Start:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 5                                              ; load the number
  call      Cube                                                ; calculate
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
