;
; FILE: coins.asm
;
; DESCRIPTION:
; Solution: counts the money in a purse.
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
; @brief   Adds coins without a multiplication.
;
; @details Three quarters, two dimes and one cent.
;
; @param   None
; @retval  eax  the money in cents
;
main:
.main_Start:
  mov       eax, 25                                             ; first quarter
  add       eax, 25                                             ; second quarter
  add       eax, 25                                             ; third quarter
  add       eax, 10                                             ; first dime
  add       eax, 10                                             ; second dime
  inc       eax                                                 ; one cent
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
