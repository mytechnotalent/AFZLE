;
; FILE: birthday.asm
;
; DESCRIPTION:
; Gives the year of a birthday to Linux.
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
; @brief   Gives a year to Linux.
;
; @details The year stands in eax when the program ends.
;
; @param   None
; @retval  eax  the year
;
main:
.main_Start:
  mov       eax, 2014                                           ; put the year into eax
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
