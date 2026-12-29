;
; FILE: wide.asm
;
; DESCRIPTION:
; Multiplies two large numbers in three ways.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LARGE                         equ 3000000000                    ; a number near the end of 32 bits

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Short:
  db        "imul eax   %u", 10, 0                              ; line for 32 bits
Text_Pair:
  db        "mul        %08X %08X", 10, 0                       ; line for the two halves
Text_Long:
  db        "imul rax   %llu", 10, 0                            ; line for 64 bits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies 3,000,000,000 by 4.
;
; @details 32 bits are too few, two times 32 bits or 64 bits are enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Short:
  lea       rdi, [Text_Short]                                   ; load address of the line
  mov       eax, LARGE                                          ; load the large number
  imul      eax, eax, 4                                         ; multiply, the front is lost
  mov       esi, eax                                            ; load the result
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pair:
  mov       eax, LARGE                                          ; load the large number
  mov       ecx, 4                                              ; load 4
  mul       ecx                                                 ; multiply into edx and eax
  mov       esi, edx                                            ; load the upper half
  mov       edx, eax                                            ; load the lower half
  lea       rdi, [Text_Pair]                                    ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
.main_Long:
  lea       rdi, [Text_Long]                                    ; load address of the line
  mov       eax, LARGE                                          ; load the large number
  imul      rax, rax, 4                                         ; multiply with 64 bits
  mov       rsi, rax                                            ; load the result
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
