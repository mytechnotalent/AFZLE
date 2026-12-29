;
; FILE: sum.asm
;
; DESCRIPTION:
; Adds all numbers from 1 to 100.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LAST                          equ 100                           ; last number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "sum %d", 10, 0                                     ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds in a loop.
;
; @details ecx is the counter, edx is the sum so far.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ecx, 1                                              ; begin with 1
  mov       edx, 0                                              ; nothing is added yet
.main_Next:
  add       edx, ecx                                            ; add the counter to the sum
  inc       ecx                                                 ; count
  cmp       ecx, LAST                                           ; compare with the last number
  jle       .main_Next                                          ; repeat until all are added
.main_Show:
  mov       esi, edx                                            ; load the sum
  lea       rdi, [Text]                                         ; load address of the line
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
