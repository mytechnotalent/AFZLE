;
; FILE: table.asm
;
; DESCRIPTION:
; Solution: shows the seven times table.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

FACTOR                        equ 7                             ; number that is multiplied

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d x %d = %d", 10, 0                               ; line for one product

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies 7 by the numbers 1 to 10.
;
; @details ebx is the counter.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the counter
  mov       edx, FACTOR                                         ; load the factor
  imul      ecx, ebx, FACTOR                                    ; calculate the product
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; count
  cmp       ebx, 10                                             ; compare with the last one
  jle       .main_Next                                          ; repeat for all ten
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
