;
; FILE: down.asm
;
; DESCRIPTION:
; Solution: counts down for a rocket.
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
Text:
  db        "%d", 10, 0                                         ; line for one number
Text_Start:
  db        "Start!", 10, 0                                     ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts from 5 down to 1.
;
; @details dec sets the zero flag, so no cmp is needed.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, 5                                              ; begin with 5
.main_Next:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  dec       ebx                                                 ; count down
  jnz       .main_Next                                          ; repeat until it is 0
.main_Start:
  lea       rdi, [Text_Start]                                   ; load address of the last line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
