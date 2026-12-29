;
; FILE: highest.asm
;
; DESCRIPTION:
; Finds the highest number of a list.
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
Text:
  db        "highest score: %d", 10, 0                          ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds the highest number of a list.
;
; @details eax holds the highest one so far. The list must not be empty.
;
; @param   rdi  address of the list
; @param   esi  how many numbers
; @retval  eax  the highest number
;
Highest:
.Highest_Start:
  mov       eax, [rdi]                                          ; begin with the first number
  xor       r10d, r10d                                          ; begin at number 0
.Highest_Next:
  cmp       [rdi+r10*4], eax                                    ; compare with the highest so far
  jle       .Highest_Skip                                       ; branch if it is not higher
  mov       eax, [rdi+r10*4]                                    ; keep it
.Highest_Skip:
  inc       r10d                                                ; go to the next number
  cmp       r10d, esi                                           ; compare with the count
  jl        .Highest_Next                                       ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Shows the highest of five scores.
;
; @details The function gets an address and a count.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Scores]                                       ; load address of the list
  mov       esi, 5                                              ; load the count
  call      Highest                                             ; find it
  mov       esi, eax                                            ; load the result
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
