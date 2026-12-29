;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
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
; @brief   Gives 200 to Linux.
;
; @details Only the lowest byte is loaded at the end.
;
; @param   None
; @retval  eax  the number 200
;
main:
.main_Start:
  mov       ecx, 0                                              ; clear all bits
  mov       cl, 200                                             ; load the lowest byte
  mov       eax, ecx                                            ; copy the whole number
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
