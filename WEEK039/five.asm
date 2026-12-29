;
; FILE: five.asm
;
; DESCRIPTION:
; Solution: a function with five numbers.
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
; @brief   Adds five numbers.
;
; @details Linux decides where the fifth one lies.
;
; @param   the five places of the convention
; @retval  eax  the sum
;
Add_Five:
.Add_Five_Calculate:
  mov       eax, edi                                            ; first number
  add       eax, esi                                            ; second number
  add       eax, edx                                            ; third number
  add       eax, ecx                                            ; fourth number
  add       eax, r8d                                            ; fifth number
  ret                                                           ; return to caller

;
; @brief   Adds 1 + 2 + 3 + 4 + 5.
;
; @details The result goes straight to Linux.
;
; @param   None
; @retval  eax  the number 15
;
main:
.main_Start:
  sub       rsp, 8                                              ; keep rsp at 16 bytes
  mov       edi, 1                                              ; first number
  mov       esi, 2                                              ; second number
  mov       edx, 3                                              ; third number
  mov       ecx, 4                                              ; fourth number
  mov       r8d, 5                                              ; fifth number
  call      Add_Five                                            ; add them
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
