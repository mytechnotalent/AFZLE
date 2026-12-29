;
; FILE: tenth.asm
;
; DESCRIPTION:
; Adds one tenth ten times.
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
Tenth:
  dd        0.1                                                 ; one tenth, or nearly
One:
  dd        1.0                                                 ; exactly one
Text:
  db        "sum %.9f, equal to 1: %d", 10, 0                   ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds in a loop and compares with 1.
;
; @details The sum is not exactly 1.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  xorps     xmm0, xmm0                                          ; nothing is added yet
  mov       ecx, 10                                             ; ten times
.main_Next:
  addss     xmm0, [Tenth]                                       ; add one tenth
  dec       ecx                                                 ; one time less
  jnz       .main_Next                                          ; repeat for all
.main_Compare:
  xor       edx, edx                                            ; expect that they are different
  ucomiss   xmm0, [One]                                         ; compare with 1
  sete      dl                                                  ; 1 if both are equal
  cvtss2sd  xmm0, xmm0                                          ; make it a number with 64 bits
  mov       esi, edx                                            ; the first whole number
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
