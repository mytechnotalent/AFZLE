;
; FILE: hit.asm
;
; DESCRIPTION:
; Solution: a function for every hit in the game.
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
; @brief   Subtracts damage and stops at 0.
;
; @details The whole game needs this rule only once.
;
; @param   edi  the health
; @param   esi  the damage
; @retval  eax  the new health
;
Hit:
.Hit_Calculate:
  mov       eax, edi                                            ; copy the health
  sub       eax, esi                                            ; subtract the damage
  jns       .Hit_Done                                           ; branch if it is not below 0
  mov       eax, 0                                              ; stop at 0
.Hit_Done:
  ret                                                           ; return to caller

;
; @brief   Hits the player three times.
;
; @details 60 - 25 is 35, then 25 is left, and the last hit is too strong.
;
; @param   None
; @retval  eax  the health at the end
;
main:
.main_Start:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 60                                             ; load the health
  mov       esi, 25                                             ; load the damage
  call      Hit                                                 ; first hit
  mov       edi, eax                                            ; hand the health on
  mov       esi, 10                                             ; load the damage
  call      Hit                                                 ; second hit
  mov       edi, eax                                            ; hand the health on
  mov       esi, 40                                             ; load the damage
  call      Hit                                                 ; third hit
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
