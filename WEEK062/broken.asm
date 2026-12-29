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

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; begin at a multiple of 16
Count:
  dd        4                                                   ; how many numbers follow
Numbers:
  dd        3, 4, 5, 6                                          ; four numbers
Text:
  db        "%d %d %d", 10, 0                                   ; line for three numbers

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Copy:
  resd      4                                                   ; room for the copy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should copy four numbers.
;
; @details The list begins 4 bytes behind a multiple of 16.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  movaps    xmm0, [Numbers]                                     ; load four numbers
  movups    [Copy], xmm0                                        ; store them
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Copy]                                         ; load the first one
  mov       edx, [Copy+4]                                       ; load the second one
  mov       ecx, [Copy+12]                                      ; load the last one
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
