;
; FILE: dot.asm
;
; DESCRIPTION:
; Solution: multiplies in pairs and adds everything.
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
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four numbers
Right:
  dd        5.0, 6.0, 7.0, 8.0                                  ; four more
Text:
  db        "%.2f", 10, 0                                       ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates 1*5 + 2*6 + 3*7 + 4*8.
;
; @details This is called the dot product.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  movaps    xmm0, [Left]                                        ; load four numbers
  mulps     xmm0, [Right]                                       ; four products
  haddps    xmm0, xmm0                                          ; add neighbors, two sums
  haddps    xmm0, xmm0                                          ; add again, one sum
.main_Show:
  cvtss2sd  xmm0, xmm0                                          ; make it a number with 64 bits
  lea       rdi, [Text]                                         ; load address of the line
  mov       eax, 1                                              ; 1 number with a point follows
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
