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
; @brief   Multiplies a number by 3.
;
; @details The lines of this function are mixed in the book.
;
; @param   edi  the number
; @retval  eax  three times the number
;
Triple:
.Triple_Calculate:
  mov       eax, edi                                            ; copy the number
  add       eax, eax                                            ; two times
  add       eax, edi                                            ; three times
  ret                                                           ; return to caller

;
; @brief   Triples 14.
;
; @details The result goes straight to Linux.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 14                                             ; load the number
  call      Triple                                              ; three times
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
