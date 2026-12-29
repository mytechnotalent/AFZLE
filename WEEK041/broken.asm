;
; FILE: broken.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Format:
  db        "%d", 0                                             ; what scanf should look for
Number:
  dd        7                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should give a typed number to Linux.
;
; @details It crashes as soon as you press Enter.
;
; @param   None
; @retval  eax  should be the number
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Format]                                       ; load address of the format
  mov       esi, [Number]                                       ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      scanf wrt ..plt                                     ; wait for the number
  mov       eax, [Number]                                       ; load the number
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
