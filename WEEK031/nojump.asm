;
; FILE: nojump.asm
;
; DESCRIPTION:
; Chooses the larger number without a jump.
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
; @brief   Gives the larger one of two numbers to Linux.
;
; @details cmovl copies only if the comparison said less.
;
; @param   None
; @retval  eax  the larger number
;
main:
.main_Start:
  mov       eax, 12                                             ; load the first number
  mov       ecx, 30                                             ; load the second number
  cmp       eax, ecx                                            ; compare both numbers
  cmovl     eax, ecx                                            ; copy the second one if larger
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
