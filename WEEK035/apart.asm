;
; FILE: apart.asm
;
; DESCRIPTION:
; Solution: how far are two numbers apart?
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
; @brief   Subtracts two numbers and removes the sign.
;
; @details The order of the two numbers does not matter.
;
; @param   edi  the first number
; @param   esi  the second number
; @retval  eax  the distance
;
Distance:
.Distance_Calculate:
  mov       eax, edi                                            ; copy the first number
  sub       eax, esi                                            ; subtract the second one
  jns       .Distance_Done                                      ; branch if it is not below 0
  neg       eax                                                 ; remove the sign
.Distance_Done:
  ret                                                           ; return to caller

;
; @brief   Measures from 10 to 30.
;
; @details The first number is smaller, so the sign must go.
;
; @param   None
; @retval  eax  the number 20
;
main:
.main_Start:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 10                                             ; load the first place
  mov       esi, 30                                             ; load the second place
  call      Distance                                            ; measure
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
