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
; @brief   Subtracts two numbers.
;
; @details The order of the two numbers matters.
;
; @param   edi  the first number
; @param   esi  the second number
; @retval  eax  the difference
;
Minus:
.Minus_Calculate:
  mov       eax, edi                                            ; copy the first number
  sub       eax, esi                                            ; subtract the second one
  ret                                                           ; return to caller

;
; @brief   Calculates 50 - 8 with a function.
;
; @details Two of these lines may change their places.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 50                                             ; load the first number
  mov       esi, 8                                              ; load the second number
  call      Minus                                               ; subtract
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
