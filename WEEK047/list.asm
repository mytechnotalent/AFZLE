;
; FILE: list.asm
;
; DESCRIPTION:
; Shows every number of a list, and its address.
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
Scores:
  dd        70, 20, 90, 40, 60                                  ; five scores
Scores_End:
Text:
  db        "number %d  distance %2d  score %d", 10, 0          ; line for one score

COUNT                         equ (Scores_End-Scores)/4         ; how many scores there are

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the list with a number that counts.
;
; @details ebx is the number of the score, r12 is the address of the list.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       r12, [Scores]                                       ; load address of the list
  mov       ebx, 0                                              ; begin with number 0
.main_Next:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the number
  lea       edx, [rbx*4]                                        ; load the distance in bytes
  mov       ecx, [r12+rbx*4]                                    ; load the score
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
