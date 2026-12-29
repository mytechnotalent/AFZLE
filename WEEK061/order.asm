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

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; begin at a multiple of 16
Places:
  dd        10, 20, 30, 40                                      ; four enemies
Steps:
  dd        1, 2, 3, 4                                          ; their speeds
Text:
  db        "%d %d %d", 10, 0                                   ; line for three numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves four enemies at once.
;
; @details paddd adds four dwords.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  movdqa    xmm0, [Places]                                      ; load four places
  paddd     xmm0, [Steps]                                       ; add four speeds
  movdqa    [Places], xmm0                                      ; store four places
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Places]                                       ; load the first place
  mov       edx, [Places+4]                                     ; load the second place
  mov       ecx, [Places+12]                                    ; load the last place
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
